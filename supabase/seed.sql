-- ======================================================================
-- RowGuard | Fake test data (Phase 2). FAKE ONLY: no real people.
-- Run on EMPTY tables, after all migrations (0001-0004).
-- To refill a project that already has data: run reset_dev_data.sql first.
-- Emails use the reserved .test domain, so no real inbox can receive them.
--
-- After running: in Supabase -> Authentication -> Add user, create a login
-- for each email you want to test with ("Auto confirm" ticked). The trigger
-- from 0002 links it to the staff row automatically.
-- ======================================================================

begin;

insert into clinic (name, room) values
  ('Cardiology Clinic',  'Room 1.04'),
  ('Dermatology Clinic', 'Room 2.11'),
  ('Diabetes Clinic',    'Room 1.12');

-- One login per role, plus a second doctor (to test "own patients only")
-- and a deactivated nurse (to test SR7).
insert into staff (full_name, role, email, is_active) values
  ('Test Reception 01', 'receptionist', 'reception1@rowguard.test', true),
  ('Test Doctor 01',    'doctor',       'doctor1@rowguard.test',    true),
  ('Test Doctor 02',    'doctor',       'doctor2@rowguard.test',    true),
  ('Test Nurse 01',     'nurse',        'nurse1@rowguard.test',     true),
  ('Test Manager 01',   'manager',      'manager1@rowguard.test',   true),
  ('Test Admin 01',     'admin',        'admin1@rowguard.test',     true),
  ('Test Nurse 02 (left)', 'nurse',     'nurse2@rowguard.test',     false);

-- Weekly schedule: each clinic is open 4 days a week, 4pm-10pm hospital time.
-- weekday 1 = Monday ... 7 = Sunday. No doctor is in two places at once.
insert into clinic_session (clinic_id, doctor_id, weekday, starts, ends)
select c.clinic_id, d.staff_id, x.weekday, time '16:00', time '22:00'
from (values
  ('Cardiology Clinic',  'doctor1@rowguard.test', 1),
  ('Cardiology Clinic',  'doctor1@rowguard.test', 3),
  ('Cardiology Clinic',  'doctor1@rowguard.test', 6),
  ('Cardiology Clinic',  'doctor2@rowguard.test', 4),
  ('Dermatology Clinic', 'doctor2@rowguard.test', 1),
  ('Dermatology Clinic', 'doctor2@rowguard.test', 2),
  ('Dermatology Clinic', 'doctor2@rowguard.test', 3),
  ('Dermatology Clinic', 'doctor1@rowguard.test', 7),
  ('Diabetes Clinic',    'doctor1@rowguard.test', 2),
  ('Diabetes Clinic',    'doctor1@rowguard.test', 4),
  ('Diabetes Clinic',    'doctor1@rowguard.test', 5),
  ('Diabetes Clinic',    'doctor2@rowguard.test', 6)
) as x (clinic, email, weekday)
join clinic c on c.name = x.clinic
join staff  d on d.email = x.email;

-- 20 fake patients. NHS numbers are 10 made-up digits starting 999.
insert into patient (nhs_number, full_name, date_of_birth, phone)
select '999000' || lpad(n::text, 4, '0'),
       'Test Patient ' || lpad(n::text, 2, '0'),
       date '1950-01-01' + (n * 997),
       '+44 7000 ' || lpad((100000 + n)::text, 6, '0')
from generate_series(1, 20) as n;

-- Appointments: the first 4 slots (4:00-5:30pm) of every session in the next
-- 7 days, starting today (hospital date), patients taken in turn.
with slots as (
  select s.doctor_id, s.clinic_id,
         ((day + s.starts + k * interval '30 minutes') at time zone 'Europe/London') as starts_at,
         row_number() over (order by day, s.starts, s.doctor_id, k) as n
  from generate_series(0, 6) as offs
  cross join lateral (select (now() at time zone 'Europe/London')::date + offs as day) as d
  join clinic_session s on s.weekday = extract(isodow from d.day)
  cross join generate_series(0, 3) as k
)
insert into appointment (patient_id, doctor_id, clinic_id, starts_at)
select p.patient_id, sl.doctor_id, sl.clinic_id, sl.starts_at
from slots sl
join patient p on p.nhs_number = '999000' || lpad((((sl.n - 1) % 20) + 1)::text, 4, '0');

-- Readings and a diagnosis for the first appointment of today.
insert into vital_signs (appointment_id, recorded_by, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg)
select a.appointment_id, (select staff_id from staff where email = 'nurse1@rowguard.test'),
       128, 82, 74, 36.9, 81.5
from appointment a order by a.starts_at limit 1;

insert into diagnosis (appointment_id, recorded_by, description, notes)
select a.appointment_id, a.doctor_id,
       'Test diagnosis: mild hypertension', 'Fake note for testing only.'
from appointment a order by a.starts_at limit 1;

-- If logins were created BEFORE this seed ran, link them now.
update staff s
   set user_id = u.id
  from auth.users u
 where s.email = lower(u.email)
   and s.user_id is null
   and u.email_confirmed_at is not null;

commit;
