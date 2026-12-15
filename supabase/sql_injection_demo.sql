-- sql_injection_demo.sql: SQL injection evidence for the report (Figure 2.1)
--
-- Shows that values sent as parameters ($1, $2...) are treated as data, not
-- SQL, the same way the Supabase client sends them from the app.
--
-- Needs psql 16 or newer (\bind sends real parameters). It does NOT work in
-- the Supabase SQL Editor, which has no \bind.
--
-- Run it on a database with migrations 0001 to 0005 + seed.sql, connected as
-- a superuser (it switches to the authenticated role itself):
--   psql -d <database> -X -e -f sql_injection_demo.sql
-- Figure 2.1 was made on a PostgreSQL 16 server loaded with migrations
-- 0001 to 0005 + seed.sql, not on Supabase.

\echo '-- Sign in as reception1 (RLS on, like the app)'
\set ECHO none
select id as rid from auth.users where email ilike 'reception1@%' \gset
\set ECHO queries
set role authenticated;
\set ECHO none
select set_config('request.jwt.claim.sub', :'rid', false) is not null as signed_in,
       public.current_staff_role() as role;
\set ECHO queries

\echo ''
\echo '-- Search 1: normal text.  $1 = Patient 01'
select full_name, nhs_number from patient
where full_name ilike '%' || $1 || '%' order by full_name limit 20
\bind 'Patient 01' \g

\echo '-- Search 2: injection attempt.  $1 = '' OR 1=1 --'
select full_name, nhs_number from patient
where full_name ilike '%' || $1 || '%' order by full_name limit 20
\bind ''' OR 1=1 --' \g

\echo '-- Booking with an attack string as the doctor id ($2)'
insert into appointment (patient_id, doctor_id, clinic_id, starts_at)
values ($1, $2, $3, $4)
\bind 9b7c6a1e-0000-4000-8000-000000000001 'x''); DROP TABLE patient; --' 9b7c6a1e-0000-4000-8000-000000000002 '2027-01-11 18:00+00' \g

\echo '-- Is the patient table still there?'
select count(*) as patients from patient;

reset role;
