// Tests for 0011: new functions start closed.
// Uses the same fake Supabase as phase3.test.mjs.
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

// Fake Supabase, with its default privileges and a fake Vault (test key only).
await db.exec(`
create schema auth;
create schema extensions;
create table auth.users (id uuid primary key default gen_random_uuid(), email text, email_confirmed_at timestamptz);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
create role anon; create role authenticated; create role service_role;
grant usage on schema public, auth to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on functions to anon, authenticated, service_role;
create schema vault;
create table vault.secrets (name text primary key, secret text not null);
create view vault.decrypted_secrets as select name, secret as decrypted_secret from vault.secrets;
insert into vault.secrets values ('diagnosis_notes_key', 'test-only-key-not-a-real-secret-0123456789');`);

const files = readdirSync(new URL('../migrations/', import.meta.url)).filter((f) => f.endsWith('.sql')).sort();
for (const f of files.filter((f) => f < '0011')) { await db.exec(R('migrations/' + f)); console.log('ran ' + f); }
await db.exec(R('seed.sql')); console.log('ran seed.sql');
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
const denied = (r) => /permission denied for function/.test(r.error ?? '');
const canRun = async (role, fn) => (await rows(`select has_function_privilege('${role}', '${fn}', 'EXECUTE') x`))[0].x;

// A function like the ones we still have to write: it skips RLS, and its
// author forgot the REVOKE.
const make = (name) => db.exec(`create function ${name} returns int language sql stable security definer
  set search_path = '' as $$ select count(*)::int from public.patient $$`);

console.log('\nBefore 0011');

await make('public.open_fn()');
let r = await as('anon', 'select public.open_fn() n');
ok(r.rows?.[0]?.n === 20, `the gap: anon runs a new function and counts ${r.rows?.[0]?.n} patients`);

await db.exec(`begin; alter default privileges for role postgres in schema public
  revoke execute on functions from public, anon, authenticated;`);
await make('public.still_open()');
ok(await canRun('anon', 'public.still_open()'), 'with "in schema public" only, anon can still run a new function');
await db.exec('rollback');

// Same as a function from 0008 or 0009 that has its own GRANT.
await make('public.granted_fn()');
await db.exec('grant execute on function public.granted_fn() to authenticated');

for (const f of files.filter((f) => f >= '0011')) { await db.exec(R('migrations/' + f)); console.log('\nran ' + f); }

await make('public.new_fn()');
r = await as('anon', 'select public.new_fn()');
ok(denied(r), 'anon cannot run a new function');
r = await as('reception1', 'select public.new_fn()');
ok(denied(r), 'staff cannot run a new function without a GRANT');
await db.exec('grant execute on function public.new_fn() to authenticated');
r = await as('reception1', 'select public.new_fn() n');
ok(r.rows?.[0]?.n === 20 && !(await canRun('anon', 'public.new_fn()')), 'after the GRANT staff can run it, and anon still cannot');

await make('private.new_fn()');
ok(!(await canRun('anon', 'private.new_fn()')) && !(await canRun('authenticated', 'private.new_fn()')), 'the same in schema private');
ok(await canRun('service_role', 'public.new_fn()'), 'service_role keeps its own EXECUTE');

r = await as('reception1', 'select public.granted_fn() n');
ok(r.rows?.[0]?.n === 20 && !(await canRun('anon', 'public.granted_fn()')), 'an older function with its own GRANT still works for staff, not for anon');

// The audit log (0007) uses trigger functions. They need no GRANT.
await db.exec(`create table public.log_test (who text);
  create function public.log_fn() returns trigger language plpgsql security definer set search_path = '' as
    $$ begin insert into public.log_test values (auth.uid()::text); return new; end $$;
  create trigger log_test after update on patient for each row execute function public.log_fn();`);
r = await as('reception1', `update patient set phone = '+44 7000 100099' where nhs_number = '9990000001' returning 1`);
ok(!r.error && (await rows('select count(*)::int n from public.log_test'))[0].n === 1 && !(await canRun('authenticated', 'public.log_fn()')),
  'a trigger function works without a GRANT');

console.log('\nOur functions');

const list = async (role) => (await rows(`select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and has_function_privilege('${role}', p.oid, 'EXECUTE') order by 1`)).map((x) => x.proname);
const anon = await list('anon');
ok(anon.length === 0, `anon cannot run any function${anon.length ? ` (can run: ${anon.join(', ')})` : ''}`);
const NEED = ['available_slots', 'current_staff_id', 'current_staff_role', 'get_diagnoses', 'slot_minutes'];
const staff = await list('authenticated');
ok(NEED.every((f) => staff.includes(f)), `staff can still run ${NEED.join(', ')}`);

r = await as('reception1', `select count(*)::int n from clinic_session s,
  lateral public.available_slots(s.clinic_id, s.doctor_id, current_date + 7 + ((s.weekday - extract(isodow from current_date)::int + 7) % 7))`);
ok(r.rows?.[0]?.n > 0, `reception still gets free slots (${r.rows?.[0]?.n ?? r.error})`);
const appt = (await rows(`select d.appointment_id id, split_part(s.email, '@', 1) doc from diagnosis d
  join appointment a using (appointment_id) join staff s on s.staff_id = a.doctor_id limit 1`))[0];
r = await as(appt.doc, `select * from public.get_diagnoses('${appt.id}')`);
ok(r.rows?.length > 0, `${appt.doc} still reads the diagnosis`);

console.log(fail ? `\n${fail} FAILURES` : '\nALL OK');
process.exit(fail ? 1 : 0);
