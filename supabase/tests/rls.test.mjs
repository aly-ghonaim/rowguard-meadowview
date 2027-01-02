// Runs every migration (in number order) + the seed on an in-memory PostgreSQL
// that imitates Supabase (auth.users, auth.uid(), anon/authenticated roles),
// then signs in as each role and checks what the security rules allow.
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

// ---- fake Supabase
await db.exec(`
create schema auth;
create schema extensions;
create table auth.users (id uuid primary key default gen_random_uuid(), email text, email_confirmed_at timestamptz);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
create role anon; create role authenticated;
grant usage on schema public, auth to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated;
-- Fake Vault for 0010 (test key only).
create schema vault;
create table vault.secrets (name text primary key, secret text not null);
create view vault.decrypted_secrets as select name, secret as decrypted_secret from vault.secrets;
insert into vault.secrets values ('diagnosis_notes_key', 'test-only-key-not-a-real-secret-0123456789');`);

for (const f of readdirSync(new URL('../migrations/', import.meta.url)).filter((f) => f.endsWith('.sql')).sort()) {
  await db.exec(R('migrations/' + f)); console.log('ran ' + f);
}
await db.exec(R('seed.sql')); console.log('ran seed.sql');

ok((await rows('select count(*)::int n from appointment'))[0].n > 0, 'appointments seeded');

// ---- login linking (0002)
await db.exec(`insert into auth.users (email, email_confirmed_at) values ('Doctor1@rowguard.test', now()), ('doctor2@rowguard.test', null), ('stranger@evil.test', now())`);
const linked = async (e) => (await rows(`select user_id is not null l from staff where email='${e}'`))[0].l;
ok(await linked('doctor1@rowguard.test'), 'confirmed login is linked (mixed-case email)');
ok(!(await linked('doctor2@rowguard.test')), 'unconfirmed login is NOT linked');
await db.exec(`update auth.users set email_confirmed_at = now() where email='doctor2@rowguard.test'`);
ok(await linked('doctor2@rowguard.test'), 'linked once the email is confirmed');
await db.exec(`insert into auth.users (email, email_confirmed_at)
  select email, now() from staff where email not in ('doctor1@rowguard.test','doctor2@rowguard.test')`);

// ---- run one statement as a signed-in user (or anon)
const as = async (who, sql) => {
  const id = who === 'anon' ? '' : (await rows(`select id from auth.users where email ilike '${who}@%'`))[0].id;
  await db.exec(`set role ${who === 'anon' ? 'anon' : 'authenticated'}; select set_config('request.jwt.claim.sub', '${id}', false);`);
  try { return { rows: (await db.query(sql)).rows }; }
  catch (e) { return { error: e.message, code: e.code }; }
  finally { await db.exec(`reset role; select set_config('request.jwt.claim.sub', '', false);`); }
};
// 'denied' = the role has no SELECT privilege (0006).
const count = async (who, table) => { const r = await as(who, `select count(*)::int n from ${table}`); return r.error ? (/permission denied/.test(r.error) ? 'denied' : r.error) : r.rows[0].n; };
const changed = async (who, sql) => { const r = await as(who, `with x as (${sql} returning 1) select count(*)::int n from x`); return r.error ?? r.rows[0].n; };

// ---- who can READ how many rows. Expected numbers are worked out from the
//      data (as the database owner) so the test does not depend on the day.
const su = async (sql) => (await rows(sql))[0].n;
const sid = (email) => `(select staff_id from staff where email='${email}')`;
const TODAY = `(starts_at at time zone 'Europe/London')::date = (now() at time zone 'Europe/London')::date`;
const apptsOf = (d) => su(`select count(*)::int n from appointment where doctor_id=${sid(d)}`);
const patientsOf = (d) => su(`select count(distinct patient_id)::int n from appointment where doctor_id=${sid(d)}`);
const vitalsOf = (d) => su(`select count(*)::int n from vital_signs v join appointment a using (appointment_id) where a.doctor_id=${sid(d)}`);
const allPatients = await su('select count(*)::int n from patient');
const allAppts = await su('select count(*)::int n from appointment');
const todayAppts = await su(`select count(*)::int n from appointment where ${TODAY}`);
const todayPatients = await su(`select count(distinct patient_id)::int n from appointment where ${TODAY}`);
const todayVitals = await su(`select count(*)::int n from vital_signs v join appointment a using (appointment_id) where ${TODAY.replaceAll('starts_at', 'a.starts_at')}`);
ok(todayAppts > 0, `seed has ${todayAppts} appointments today`);
const expected = {
  //            clinic staff patient appointment vital_signs diagnosis
  reception1: [3, 3, allPatients, allAppts, 0, 0],
  doctor1:    [3, 1, await patientsOf('doctor1@rowguard.test'), await apptsOf('doctor1@rowguard.test'), await vitalsOf('doctor1@rowguard.test'), await vitalsOf('doctor1@rowguard.test')],
  doctor2:    [3, 1, await patientsOf('doctor2@rowguard.test'), await apptsOf('doctor2@rowguard.test'), await vitalsOf('doctor2@rowguard.test'), await vitalsOf('doctor2@rowguard.test')],
  nurse1:     [3, 3, todayPatients, todayAppts, todayVitals, 0],
  manager1:   [3, 3, 0, 0, 0, 0], // own row + the 2 doctors (builds the schedule)
  admin1:     [3, 7, 0, 0, 0, 0],
  nurse2:     [0, 0, 0, 0, 0, 0], // deactivated (SR7)
  stranger:   [0, 0, 0, 0, 0, 0], // login with no staff row (SR3)
  anon:       ['denied', 'denied', 'denied', 'denied', 'denied', 'denied'] // 0006
};
const tables = ['clinic', 'staff', 'patient', 'appointment', 'vital_signs', 'diagnosis'];
for (const [who, want] of Object.entries(expected)) {
  const got = [];
  for (const t of tables) got.push(await count(who, t));
  ok(JSON.stringify(got) === JSON.stringify(want), `${who.padEnd(10)} reads ${JSON.stringify(got)} (expected ${JSON.stringify(want)})`);
}
ok(await count('reception1', 'clinic_session') === 12 && await count('anon', 'clinic_session') === 'denied', 'staff read the 12 weekly sessions; anon is denied');

// ---- manager statistics view (FR7): counts, never names
let r = await as('manager1', 'select sum(today)::int t, count(*)::int c from clinic_appointment_stats');
ok(r.rows[0].c === 3 && r.rows[0].t === todayAppts, `manager sees counts for 3 clinics, ${todayAppts} today`);
r = await as('reception1', 'select count(*)::int c from clinic_appointment_stats');
ok(r.rows[0].c === 0, 'non-manager gets no statistics rows');
r = await as('anon', 'select count(*)::int c from clinic_appointment_stats');
ok(!!r.error, 'anon cannot read the statistics view');

// ---- appointment writes (doctor1 works at Cardiology on Mondays 4pm-10pm)
const P = `(select patient_id from patient where nhs_number='9990000020')`;
const D1 = sid('doctor1@rowguard.test');
const CARD = `(select clinic_id from clinic where name='Cardiology Clinic')`;
const DERM = `(select clinic_id from clinic where name='Dermatology Clinic')`;
const MON = `((date_trunc('week', now() at time zone 'Europe/London')::date + 14)`; // a Monday 2 weeks ahead
const at = (hhmm) => `(${MON} + time '${hhmm}') at time zone 'Europe/London')`;
const book = (time, clinic = CARD, doctor = D1) => `insert into appointment (patient_id, doctor_id, clinic_id, starts_at) values (${P}, ${doctor}, ${clinic}, ${at(time)})`;
r = await as('reception1', book('18:00')); ok(!r.error, 'reception books a slot inside the schedule (FR1)');
r = await as('reception1', book('18:00')); ok(/one_patient_per_doctor_slot/.test(r.error), 'double booking refused by the unique index (FR1)');
r = await as('reception1', book('10:00')); ok(/does not work at this clinic/.test(r.error), 'booking outside working hours refused by the trigger');
r = await as('reception1', book('18:00', DERM)); ok(/does not work at this clinic/.test(r.error), 'booking a doctor at a clinic they do not work at refused');
r = await as('reception1', book('18:10')); ok(/hour or half hour/.test(r.error), 'booking off the 30-minute grid refused');
r = await as('reception1', book('18:30', CARD, sid('reception1@rowguard.test'))); ok(/not an active doctor/.test(r.error), 'receptionist as the doctor refused (SR8a)');
r = await as('doctor1', book('19:00')); ok(/row-level security/.test(r.error), 'doctor cannot book');
r = await as('reception1', `select count(*)::int n from public.available_slots(${CARD}, ${D1}, ${MON}))`);
ok(r.rows?.[0]?.n === 11, `free slots that Monday: ${r.rows?.[0]?.n} of 12 (one is booked)`);
ok(await changed('reception1', `update appointment set status='cancelled' where starts_at=${at('18:00')}`) === 1, 'reception changes status (FR4): 1 row');
r = await as('reception1', `select count(*)::int n from public.available_slots(${CARD}, ${D1}, ${MON}))`);
ok(r.rows?.[0]?.n === 12, 'a cancelled slot is free again');
ok(await changed('doctor1', `update appointment set status='no_show' where starts_at=${at('18:00')}`) === 0, 'doctor changes status: 0 rows (refused silently)');
ok(/permission denied/.test(await changed('reception1', `delete from appointment where starts_at=${at('18:00')}`)), 'nobody can delete a booking: permission denied');

// ---- safe status change (0008). A and B both open the booking at version v.
r = await as('reception1', book('19:30'));
ok(!r.error, 'reception books 19:30');
const appt = (await rows(`select appointment_id id, version v from appointment where starts_at=${at('19:30')}`))[0];
const setStatus = (who, status, v) => as(who, `select public.set_appointment_status(
  p_appointment_id => '${appt.id}', p_status => '${status}', p_version => ${v}) v`);
const now = async () => (await rows(`select status, version v from appointment where appointment_id='${appt.id}'`))[0];
ok(appt.v === 1, 'a new booking starts at version 1');
r = await setStatus('reception1', 'attended', appt.v);
ok(r.rows?.[0]?.v === 2, `A saves first: version 1 becomes 2 (${r.error ?? 'ok'})`);
r = await setStatus('reception1', 'cancelled', appt.v);
ok(r.code === 'PT409' && (await now()).status === 'attended', `B saves with the old version: refused, A's change is kept (${r.code}: ${r.error})`);
r = await setStatus('reception1', 'cancelled', 2);
ok(r.rows?.[0]?.v === 3, 'B reloads and saves again: accepted');
for (const who of ['doctor1', 'nurse1', 'manager1', 'admin1', 'nurse2', 'stranger']) {
  r = await setStatus(who, 'booked', 3);
  ok(r.code === '42501' && (await now()).v === 3, `${who} cannot change a status (${r.code})`);
}
r = await setStatus('anon', 'booked', 3); ok(/permission denied for function/.test(r.error), 'anon cannot call set_appointment_status');
r = await setStatus('reception1', 'lost', 3); ok(r.code === '23514' && (await now()).v === 3, `a made-up status is refused (${r.error})`);
r = await as('reception1', book('19:30')); ok(!r.error, 'the cancelled 19:30 slot is booked by someone else');
r = await setStatus('reception1', 'booked', 3);
ok(r.code === '23505' && /already has a booking/.test(r.error) && (await now()).status === 'cancelled', `the cancelled booking cannot take the slot back (${r.error})`);
r = await as('reception1', `update appointment set status='cancelled', version=99 where appointment_id='${appt.id}'`);
ok((await now()).v === 4, 'the app cannot choose the version: 99 is ignored, it becomes 4');
r = await as('reception1', book('20:30').replace('starts_at) values', 'starts_at, version) values').replace(/\)$/, ', 99)'));
ok(!r.error && (await rows(`select version v from appointment where starts_at=${at('20:30')}`))[0]?.v === 1, `nor on a new booking (${r.error ?? 'ok'})`);

// ---- schedule (clinic_session)
const sess = (wd, from, to) => `insert into clinic_session (clinic_id, doctor_id, weekday, starts, ends) values (${DERM}, ${D1}, ${wd}, '${from}', '${to}')`;
r = await as('manager1', sess(1, '17:00', '19:00')); ok(/another session at that time/.test(r.error), 'a doctor cannot work two overlapping sessions');
r = await as('manager1', sess(1, '09:00', '12:00')); ok(!r.error, 'manager adds a morning session');
r = await as('reception1', sess(5, '09:00', '12:00')); ok(/row-level security/.test(r.error), 'reception cannot change the schedule');

// ---- vital signs (FR5, SR8b): recorded_by comes from the login
const todayAppt = `(select appointment_id from appointment where doctor_id=${D1} and ${TODAY} order by starts_at limit 1)`;
const futureAppt = `(select appointment_id from appointment where not (${TODAY}) order by starts_at limit 1)`;
r = await as('nurse1', `insert into vital_signs (appointment_id, heart_rate) values (${todayAppt}, 72) returning (recorded_by = public.current_staff_id()) mine`);
ok(r.rows?.[0]?.mine === true, 'nurse records readings; recorded_by filled from her login');
r = await as('nurse1', `insert into vital_signs (appointment_id, recorded_by, heart_rate) values (${todayAppt}, ${D1}, 72)`);
ok(/row-level security/.test(r.error), "nurse cannot save readings under a colleague's name");
r = await as('nurse1', `insert into vital_signs (appointment_id, heart_rate) values (${futureAppt}, 72)`);
ok(/row-level security/.test(r.error), 'nurse cannot record readings for a non-today appointment');
r = await as('reception1', `insert into vital_signs (appointment_id, recorded_by, heart_rate) values (${todayAppt}, ${D1}, 72)`);
ok(/row-level security/.test(r.error), 'reception cannot record readings (SR11)');

// ---- diagnosis (FR6, SR1, SR2, SR8a)
const doc2Appt = `(select appointment_id from appointment where doctor_id=${sid('doctor2@rowguard.test')} order by starts_at limit 1)`;
r = await as('doctor1', `insert into diagnosis (appointment_id, description) values (${todayAppt}, 'Test')`);
ok(!r.error, 'doctor writes a diagnosis for their own appointment');
r = await as('doctor1', `insert into diagnosis (appointment_id, description) values (${doc2Appt}, 'Test')`);
ok(/row-level security/.test(r.error), "doctor cannot write a diagnosis on another doctor's appointment");
r = await as('nurse1', `insert into diagnosis (appointment_id, recorded_by, description) values (${todayAppt}, ${D1}, 'Test')`);
ok(/row-level security|permission denied/.test(r.error), 'nurse cannot write a diagnosis');

// ---- staff and roles (FR8, SR6)
ok(await changed('admin1', `update staff set role='doctor' where email='admin1@rowguard.test'`) === 0, 'admin cannot change their own role: 0 rows');
ok(await changed('doctor1', `update staff set role='admin' where email='doctor1@rowguard.test'`) === 0, 'doctor cannot make themselves admin: 0 rows');
ok(await changed('admin1', `update staff set role='nurse' where email='doctor2@rowguard.test'`) === 1, "admin can change a colleague's role");
await db.exec(`update staff set role='doctor' where email='doctor2@rowguard.test'`);
r = await as('admin1', `update staff set user_id = (select id from auth.users where email ilike 'admin1@%') where email='doctor1@rowguard.test'`);
ok(/permission denied/.test(r.error), "admin cannot attach a login to someone else's staff row (column privilege)");
r = await as('admin1', `insert into staff (full_name, role, email) values ('Test Nurse 03', 'nurse', 'nurse3@rowguard.test')`);
ok(!r.error, 'admin adds a staff member (FR8)');
r = await as('reception1', `insert into staff (full_name, role) values ('Sneaky', 'admin')`);
ok(!!r.error, 'reception cannot add staff');

// ---- clinic
ok(await changed('manager1', `update clinic set room='Room 9.99' where name='Cardiology Clinic'`) === 1, 'manager updates clinic details');
ok(await changed('reception1', `update clinic set room='X' where name='Cardiology Clinic'`) === 0, 'reception cannot change clinics: 0 rows');

// ---- functions
r = await as('anon', 'select public.link_staff_login()');
ok(/permission denied/.test(r.error), 'anon cannot call link_staff_login');

console.log(fail ? `${fail} FAILURES` : 'ALL OK');
process.exit(fail ? 1 : 0);
