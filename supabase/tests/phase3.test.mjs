// Phase 3 security tests: 0006 (GRANT and REVOKE) and 0010 (encrypted notes,
// masked patient view). Uses the same fake Supabase as rls.test.mjs.
// Run: cd supabase/tests && npm install && npm test
import { PGlite } from '@electric-sql/pglite';
import { pg_trgm } from '@electric-sql/pglite/contrib/pg_trgm';
import { pgcrypto } from '@electric-sql/pglite/contrib/pgcrypto';
import { readFileSync, readdirSync } from 'node:fs';

const R = (f) => readFileSync(new URL('../' + f, import.meta.url), 'utf8');
const db = new PGlite({ extensions: { pg_trgm, pgcrypto } });
let fail = 0;
const ok = (cond, msg) => { console.log((cond ? 'ok   ' : 'FAIL ') + msg); if (!cond) fail++; };
const rows = async (sql) => (await db.query(sql)).rows;
const KEY = 'test-only-key-not-a-real-secret-0123456789';

// Fake Supabase, with its default privileges and a fake Vault (test key only).
await db.exec(`
create schema auth;
create schema extensions;
create table auth.users (id uuid primary key default gen_random_uuid(), email text, email_confirmed_at timestamptz);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
create role anon; create role authenticated;
grant usage on schema public, auth to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated;
alter default privileges in schema public grant all on functions to anon, authenticated;
create schema vault;
create table vault.secrets (name text primary key, secret text not null);
create view vault.decrypted_secrets as select name, secret as decrypted_secret from vault.secrets;
insert into vault.secrets values ('diagnosis_notes_key', '${KEY}');`);

// The seed runs before 0010, because the live database already has data.
const files = readdirSync(new URL('../migrations/', import.meta.url)).filter((f) => f.endsWith('.sql')).sort();
for (const f of files.filter((f) => f < '0010')) { await db.exec(R('migrations/' + f)); console.log('ran ' + f); }
await db.exec(R('seed.sql')); console.log('ran seed.sql');
const before = await rows('select description, notes from diagnosis');
for (const f of files.filter((f) => f >= '0010')) { await db.exec(R('migrations/' + f)); console.log('ran ' + f); }
await db.exec(`insert into auth.users (email, email_confirmed_at) select email, now() from staff`);

// Run one statement as a signed-in user, or as anon.
const idOf = async (who) => (who === 'anon' ? '' : (await rows(`select id from auth.users where email ilike '${who}@%'`))[0].id);
const as = async (who, sql) => {
  const id = await idOf(who);
  await db.exec(`set role ${who === 'anon' ? 'anon' : 'authenticated'}; select set_config('request.jwt.claim.sub', '${id}', false);`);
  try { return { rows: (await db.query(sql)).rows }; }
  catch (e) { return { error: e.message }; }
  finally { await db.exec(`reset role; select set_config('request.jwt.claim.sub', '', false);`); }
};
const denied = (r) => /permission denied/.test(r.error ?? '');

// Try a TRUNCATE, count what is left, then undo it.
const LEFT = `select (select count(*) from patient) + (select count(*) from appointment)
            + (select count(*) from vital_signs) + (select count(*) from diagnosis) as n`;
const total = Number((await rows(LEFT))[0].n);
const truncate = async (who, sql) => {
  await db.exec(`begin; set local role ${who === 'anon' ? 'anon' : 'authenticated'};`);
  try {
    await db.exec(sql);
    await db.exec('reset role');
    return { worked: `it worked, ${Number((await rows(LEFT))[0].n)} of ${total} rows left` };
  } catch (e) { return { error: e.message }; }
  finally { await db.exec('rollback'); }
};

console.log('\n0006: GRANT and REVOKE');

const pg17 = Number((await rows(`select current_setting('server_version_num') v`))[0].v) >= 170000;
const PRIVS = ['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER', ...(pg17 ? ['MAINTAIN'] : [])];
const privs = async (role, t) => {
  const got = [];
  for (const p of PRIVS) if ((await rows(`select has_table_privilege('${role}', 'public.${t}', '${p}') x`))[0].x) got.push(p);
  return got;
};

const open = [];
for (const t of ['clinic', 'clinic_session', 'staff', 'patient', 'appointment', 'vital_signs', 'diagnosis', 'clinic_appointment_stats', 'patient_masked'])
  if ((await privs('anon', t)).length) open.push(t);
ok(open.length === 0, `anon has no privileges on any table${open.length ? ` (has: ${open.join(', ')})` : ''}`);

// The permission matrix. staff and diagnosis also have column grants (below).
const matrix = {
  clinic: 'SELECT, UPDATE',
  clinic_session: 'SELECT, INSERT, UPDATE, DELETE',
  staff: 'SELECT',
  patient: 'SELECT, INSERT, UPDATE',
  appointment: 'SELECT, INSERT, UPDATE',
  vital_signs: 'SELECT, INSERT',
  diagnosis: '',
};
for (const [t, want] of Object.entries(matrix)) {
  const got = (await privs('authenticated', t)).join(', ');
  ok(got === want, `authenticated on ${t.padEnd(14)}: ${got || 'column grants only'}`);
}
const col = async (t, c, p) => (await rows(`select has_column_privilege('authenticated', 'public.${t}', '${c}', '${p}') x`))[0].x;
ok(await col('staff', 'role', 'UPDATE') && await col('staff', 'full_name', 'INSERT'), 'staff: name, role, email and active can be written');
ok(!(await col('staff', 'user_id', 'UPDATE')) && !(await col('staff', 'user_id', 'INSERT')) && !(await col('staff', 'staff_id', 'UPDATE')),
  'staff: user_id and staff_id cannot be written');

for (const [who, sql] of [['anon', 'truncate patient cascade'], ['reception1', 'truncate patient cascade'], ['anon', 'truncate diagnosis']]) {
  const r = await truncate(who, sql);
  ok(denied(r), `${who}: ${sql} (${r.worked ?? r.error})`);
}

let r = await as('reception1', 'delete from patient');
ok(denied(r), 'reception cannot delete patients');
r = await as('manager1', `delete from clinic_session where session_id = (select session_id from clinic_session limit 1) returning 1`);
ok(!r.error && r.rows.length === 1, 'manager can delete a clinic session');

await db.exec('alter table patient disable row level security');
r = await as('anon', 'select count(*)::int n from patient');
ok(denied(r), `RLS switched off on patient: anon ${r.error ? 'is still refused' : `reads ${r.rows[0].n} patients`}`);
await db.exec('alter table patient enable row level security');

await db.exec('create table public.new_table (x int)');
const fresh = [...(await privs('anon', 'new_table')), ...(await privs('authenticated', 'new_table'))];
ok(fresh.length === 0, 'a new table starts with no access');
await db.exec('drop table public.new_table');

const fns = (await rows(`select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private') and has_function_privilege('anon', p.oid, 'EXECUTE') order by 1`)).map((x) => x.proname);
ok(fns.length === 0, `anon cannot run any of our functions${fns.length ? ` (can run: ${fns.join(', ')})` : ''}`);

console.log('\n0010: encrypted notes');

const after = await rows(`select notes, left(encode(notes_enc, 'hex'), 32) || '...' as enc,
  extensions.pgp_sym_decrypt(notes_enc, '${KEY}') as plain from diagnosis`);
console.log(`     before: notes = ${before[0].notes}`);
console.log(`     after:  notes = ${after[0].notes}, notes_enc = ${after[0].enc}`);
ok(before.length > 0 && before.every((b) => b.notes) && after.every((a) => a.notes === null && a.enc), 'notes saved before 0010 are now encrypted');
ok(after.map((a) => a.plain).join() === before.map((b) => b.notes).join(), 'the same text comes back with the key');

// The same insert the app sends (clinical_data.dart).
const NOTE = 'Fake note: chest pain when walking';
const appt = `(select appointment_id from appointment where doctor_id = (select staff_id from staff where email = 'doctor1@rowguard.test') order by starts_at limit 1)`;
r = await as('doctor1', `insert into diagnosis (appointment_id, description, notes) values (${appt}, 'Test angina', '${NOTE}')`);
ok(!r.error, `doctor1 saves a diagnosis with notes${r.error ? ': ' + r.error : ''}`);
const raw = (await rows(`select notes, encode(notes_enc, 'escape') e from diagnosis where description = 'Test angina'`))[0];
ok(raw.notes === null && !raw.e.includes('chest pain'), 'the raw table does not show the note');
ok((await rows(`select extensions.pgp_sym_encrypt('same', '${KEY}') <> extensions.pgp_sym_encrypt('same', '${KEY}') x`))[0].x,
  'the same note looks different each time it is encrypted');

r = await as('doctor1', `select notes from public.get_diagnoses(${appt}) where description = 'Test angina'`);
ok(r.rows?.[0]?.notes === NOTE, 'doctor1 (own appointment) reads the note');
const id = (await rows(`select ${appt} id`))[0].id;
for (const who of ['doctor2', 'nurse1', 'reception1', 'manager1', 'admin1']) {
  r = await as(who, `select * from public.get_diagnoses('${id}')`);
  ok(!r.error && r.rows.length === 0, `${who} gets no rows`);
}
r = await as('anon', `select * from public.get_diagnoses('${id}')`);
ok(denied(r), 'anon cannot call get_diagnoses');

r = await as('doctor1', 'select notes_enc from diagnosis limit 1');
ok(denied(r), 'the app cannot read notes_enc');
r = await as('doctor1', `insert into diagnosis (appointment_id, description, notes_enc) values ('${id}', 'X', 'abc')`);
ok(denied(r), 'the app cannot write notes_enc');

await db.exec('delete from vault.secrets');
r = await as('doctor1', `insert into diagnosis (appointment_id, description, notes) values ('${id}', 'No key', 'text')`);
const saved = (await rows(`select count(*)::int n from diagnosis where description = 'No key'`))[0].n;
ok(/Encryption key is not set up/.test(r.error ?? '') && saved === 0, 'no key in Vault: the note is refused and not saved');
await db.exec(`insert into vault.secrets values ('diagnosis_notes_key', '${KEY}')`);

console.log('\n0010: masked patient view');

r = await as('reception1', 'select nhs_number_masked m, birth_year y from patient_masked order by full_name limit 1');
ok(/^\*{7}\d{3}$/.test(r.rows?.[0]?.m ?? '') && Number.isInteger(r.rows?.[0]?.y), `reception sees ${r.rows?.[0]?.m}, born ${r.rows?.[0]?.y}`);
for (const who of ['doctor1', 'nurse1', 'admin1']) {
  const v = (await as(who, 'select count(*)::int n from patient_masked')).rows[0].n;
  const t = (await as(who, 'select count(*)::int n from patient')).rows[0].n;
  ok(v === t, `${who} sees the same patients in the view and the table (${v})`);
}
r = await as('anon', 'select * from patient_masked');
ok(denied(r), 'anon cannot read the view');

console.log(fail ? `\n${fail} FAILURES` : '\nALL OK');
process.exit(fail ? 1 : 0);
