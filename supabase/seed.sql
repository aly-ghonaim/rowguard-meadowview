-- ======================================================================
-- RowGuard | Fake test data (Phase 2). FAKE ONLY: no real people.
-- Run once on fresh tables, after migrations 0001 and 0002.
-- Emails use the reserved .test domain, so no real inbox can receive them.
--
-- After running: in Supabase -> Authentication -> Add user, create a login
-- for each email you want to test with ("Auto confirm" ticked). The trigger
-- from 0002 links it to the staff row automatically.
-- ======================================================================

begin;

insert into clinic (name, room, opening_hours) values
  ('Cardiology Clinic',  'Room 1.04', 'Mon-Fri 09:00-17:00'),
  ('Dermatology Clinic', 'Room 2.11', 'Mon-Thu 09:00-16:00'),
  ('Diabetes Clinic',    'Room 1.12', 'Tue-Fri 08:30-15:30');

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

-- 20 fake patients. NHS numbers are 10 made-up digits starting 999.
insert into patient (nhs_number, full_name, date_of_birth, phone)
select '999000' || lpad(n::text, 4, '0'),
       'Test Patient ' || lpad(n::text, 2, '0'),
       date '1950-01-01' + (n * 997),
       '+44 7000 ' || lpad((100000 + n)::text, 6, '0')
from generate_series(1, 20) as n;

-- Today's appointments: 8 slots between 09:00 and 16:00 hospital time,
-- alternating between the two doctors and the three clinics.
insert into appointment (patient_id, doctor_id, clinic_id, starts_at)
select p.patient_id,
       (select staff_id from staff where email = case when n % 2 = 0
          then 'doctor1@rowguard.test' else 'doctor2@rowguard.test' end),
       (select clinic_id from clinic order by name offset (n % 3) limit 1),
       ((current_date + time '09:00') at time zone 'Europe/London') + (n - 1) * interval '1 hour'
from generate_series(1, 8) as n
join patient p on p.nhs_number = '999000' || lpad(n::text, 4, '0');

-- One future appointment a day over the next 12 days, for the other 12 patients.
insert into appointment (patient_id, doctor_id, clinic_id, starts_at)
select p.patient_id,
       (select staff_id from staff where email = 'doctor1@rowguard.test'),
       (select clinic_id from clinic order by name offset (n % 3) limit 1),
       ((current_date + (n - 8) + time '10:00') at time zone 'Europe/London')
from generate_series(9, 20) as n
join patient p on p.nhs_number = '999000' || lpad(n::text, 4, '0');

-- Readings and a diagnosis for the first appointment of the day.
insert into vital_signs (appointment_id, recorded_by, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg)
select a.appointment_id, (select staff_id from staff where email = 'nurse1@rowguard.test'),
       128, 82, 74, 36.9, 81.5
from appointment a join patient p using (patient_id)
where p.nhs_number = '9990000001';

insert into diagnosis (appointment_id, recorded_by, description, notes)
select a.appointment_id, a.doctor_id,
       'Test diagnosis: mild hypertension', 'Fake note for testing only.'
from appointment a join patient p using (patient_id)
where p.nhs_number = '9990000001';

-- If logins were created BEFORE this seed ran, link them now.
update staff s
   set user_id = u.id
  from auth.users u
 where s.email = lower(u.email)
   and s.user_id is null
   and u.email_confirmed_at is not null;

commit;
