-- bulk_test_data.sql: FAKE data in bulk, only to show what indexes do.
-- With 20 rows PostgreSQL always reads the whole table (it is faster), so
-- EXPLAIN would prove nothing. This adds:
--   5,000 patients        NHS numbers 998xxxxxxx, names "Bulk Patient 00001"...
--   ~7,500 appointments   every session slot of the PAST year (today and
--                         the future are untouched, so the app looks the same)
--   ~6,000 vital signs    one per attended appointment, by nurse1
--   ~2,000 diagnoses      on some attended appointments, by their doctor
-- Every appointment still passes the booking trigger (doctor works at that
-- clinic at that time) because the times come from clinic_session.
--
-- Run AFTER seed.sql, in the Supabase SQL Editor, once.
-- To remove it: run reset_dev_data.sql, then seed.sql.

begin;

do $$
begin
  if exists (select 1 from patient where nhs_number like '998%') then
    raise exception 'Bulk data is already loaded.';
  end if;
end $$;

insert into patient (nhs_number, full_name, date_of_birth)
select '998' || lpad(i::text, 7, '0'),
       'Bulk Patient ' || lpad(i::text, 5, '0'),
       date '1940-01-01' + (i * 37) % 25000
from generate_series(1, 5000) as i;

-- Every 30-minute slot of every weekly session, for each past day of the
-- last year, given to the bulk patients in turn.
with slot as (
  select s.clinic_id, s.doctor_id,
         (g.day::date + s.starts + make_interval(mins => 30 * k))
           at time zone 'Europe/London' as starts_at,
         row_number() over (order by g.day, s.starts, s.doctor_id, k) as n
  from clinic_session s
  cross join generate_series(current_date - 365, current_date - 1,
                             interval '1 day') as g(day)
  cross join generate_series(0, 47) as k
  where extract(isodow from g.day) = s.weekday
    and make_interval(mins => 30 * (k + 1)) <= s.ends - s.starts
),
bulk as (
  select patient_id, row_number() over (order by nhs_number) as i
  from patient where nhs_number like '998%'
)
insert into appointment (patient_id, doctor_id, clinic_id, starts_at, status)
select b.patient_id, s.doctor_id, s.clinic_id, s.starts_at,
       case when s.n % 15 = 0 then 'cancelled'
            when s.n % 10 = 0 then 'no_show'
            else 'attended' end
from slot s
join bulk b on b.i = s.n % 5000 + 1;

insert into vital_signs (appointment_id, recorded_by, recorded_at,
                         systolic_bp, diastolic_bp, heart_rate,
                         temperature_c, weight_kg)
select a.appointment_id,
       (select staff_id from staff where email = 'nurse1@rowguard.test'),
       a.starts_at + interval '5 minutes',
       100 + floor(random() * 40)::int,
       60 + floor(random() * 30)::int,
       55 + floor(random() * 45)::int,
       round((36 + random() * 1.9)::numeric, 1),
       round((50 + random() * 60)::numeric, 1)
from appointment a
join patient p using (patient_id)
where p.nhs_number like '998%' and a.status = 'attended';

insert into diagnosis (appointment_id, recorded_by, recorded_at, description)
select a.appointment_id, a.doctor_id, a.starts_at + interval '20 minutes',
       'Bulk test diagnosis'
from appointment a
join patient p using (patient_id)
where p.nhs_number like '998%' and a.status = 'attended'
  and extract(day from a.starts_at)::int % 3 = 0;

-- Refresh the planner's statistics so it knows the tables are big now.
analyze patient, appointment, vital_signs, diagnosis;

commit;

-- Check: how many rows each table has now.
select 'patient' as tbl, count(*) from patient
union all select 'appointment', count(*) from appointment
union all select 'vital_signs', count(*) from vital_signs
union all select 'diagnosis', count(*) from diagnosis;
