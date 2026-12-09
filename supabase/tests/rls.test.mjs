// Runs every migration + seed on an in-memory PostgreSQL that imitates Supabase
// (auth.users, auth.uid(), anon/authenticated roles), then checks the security rules.
// Run: cd supabase/tests && npm install && npm test
// Fake Supabase: auth schema, auth.uid() from a session setting, anon/authenticated roles.
import { PGlite } from '@electric-sql/pglite';
import { readFileSync } from 'node:fs';
const R = (f) => readFileSync(new URL('../' + f, import.meta.url), 'utf8');
const db = new PGlite(); let fail = 0;
const ok = (c, m) => { console.log((c ? 'ok   ' : 'FAIL ') + m); if (!c) fail++; };
await db.exec(`
create schema auth;
create table auth.users (id uuid primary key default gen_random_uuid(), email text, email_confirmed_at timestamptz);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
create role anon; create role authenticated;
grant usage on schema public, auth to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated;`);
await db.exec(R('migrations/0001_init.sql')); console.log('0001 ran');
await db.exec(R('migrations/0002_staff_login_link.sql')); console.log('0002 ran');
await db.exec(R('seed.sql')); console.log('seed ran');
const one = async (sql) => (await db.query(sql)).rows;
ok((await one('select count(*)::int n from appointment'))[0].n === 20, '20 appointments seeded');
ok((await one(`select count(*)::int n from appointment where (starts_at at time zone 'Europe/London')::date = (now() at time zone 'Europe/London')::date`))[0].n === 8, '8 appointments today');
// login linking
await db.exec(`insert into auth.users (email, email_confirmed_at) values ('Doctor1@rowguard.test', now()), ('doctor2@rowguard.test', null), ('stranger@evil.test', now()), ('nurse2@rowguard.test', now())`);
const link = async (e) => (await one(`select user_id is not null l from staff where email='${e}'`))[0].l;
ok(await link('doctor1@rowguard.test'), 'confirmed login linked (mixed-case email)');
ok(!(await link('doctor2@rowguard.test')), 'unconfirmed login NOT linked');
await db.exec(`update auth.users set email_confirmed_at = now() where email='doctor2@rowguard.test'`);
ok(await link('doctor2@rowguard.test'), 'linked once email confirmed');
// as each user
const as = async (email, sql) => {
  const u = (await one(`select id from auth.users where email ilike '${email}'`))[0]?.id ?? '';
  await db.exec(`set role authenticated; select set_config('request.jwt.claim.sub', '${u}', false);`);
  try { return (await db.query(sql)).rows; } finally { await db.exec(`reset role; select set_config('request.jwt.claim.sub', '', false);`); }
};
let r = await as('doctor1@rowguard.test', 'select full_name, role from staff');
ok(r.length === 1 && r[0].role === 'doctor', 'doctor1 reads only own staff row: ' + JSON.stringify(r));
r = await as('doctor1@rowguard.test', 'select public.current_staff_role() r'); ok(r[0].r === 'doctor', 'current_staff_role() = doctor');
r = await as('stranger@evil.test', 'select * from staff'); ok(r.length === 0, 'unknown login reads 0 staff rows');
r = await as('nurse2@rowguard.test', 'select * from staff'); ok(r.length === 0, 'deactivated nurse reads 0 rows (SR7)');
r = await as('nurse2@rowguard.test', 'select public.current_staff_role() r'); ok(r[0].r === null, 'deactivated nurse has no role');
r = await as('doctor1@rowguard.test', 'select * from diagnosis'); ok(r.length === 0, 'diagnosis still closed (no policy yet)');
await db.exec('set role anon'); r = (await db.query('select * from staff')).rows; await db.exec('reset role'); ok(r.length === 0, 'anon reads 0 staff rows');
await db.exec('set role anon');
try { await db.query('select public.link_staff_login()'); ok(false, 'anon could call link_staff_login'); } catch (e) { ok(/permission denied/.test(e.message), 'anon cannot call link_staff_login'); }
await db.exec('reset role');
console.log(fail ? fail + ' FAILURES' : 'ALL OK');
