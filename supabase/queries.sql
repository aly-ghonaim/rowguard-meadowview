-- queries.sql: the joins, subqueries and views the app uses (Phase 2, DML).
-- Run ONE query at a time in the Supabase SQL Editor (highlight it, press
-- Run): the editor only shows the last result. Screenshot each result.
--
-- The app does not send this SQL text: it asks through the Supabase client,
-- which turns the request into the same SQL with the values sent separately
-- (never pasted into the text, so no SQL injection). The SQL Editor runs as
-- the database owner, so RLS does not filter these results; in the app each
-- role only gets the rows its rules allow.
-- Sample values (doctor1, NHS number 9990000001) come from seed.sql.

-- Q1. JOIN (4 tables): today's appointments with names.
-- Used by: Today's appointments screen and the Home dashboard (FR2).
-- Joins appointment to patient, clinic and staff so the app gets names in
-- ONE request instead of fetching ids and stitching them together.
select a.starts_at at time zone 'Europe/London' as uk_time,
       p.full_name  as patient,
       c.name       as clinic,
       d.full_name  as doctor,
       a.status
from appointment a
join patient p on p.patient_id = a.patient_id
join clinic  c on c.clinic_id  = a.clinic_id
join staff   d on d.staff_id   = a.doctor_id
where (a.starts_at at time zone 'Europe/London')::date
    = (now() at time zone 'Europe/London')::date
order by c.name, a.starts_at;

-- Q2. JOIN + GROUP BY: each doctor's weekly hours at one clinic.
-- Used by: Book appointment, step 3 (pick a doctor). Doctors with the same
-- name are told apart by their days.
select d.full_name as doctor,
       string_agg(to_char(date '2024-01-01' + s.weekday - 1, 'Dy'), ', '
                  order by s.weekday) as days,
       min(s.starts) as starts,
       max(s.ends)   as ends
from clinic_session s
join staff  d on d.staff_id  = s.doctor_id
join clinic c on c.clinic_id = s.clinic_id
where c.name = 'Cardiology Clinic'
group by d.staff_id, d.full_name
order by d.full_name;

-- Q3. SUBQUERY (NOT EXISTS) inside a function: free 30-minute times.
-- Used by: Book appointment, step 5 (pick a time). available_slots() lists
-- every slot in the doctor's session that day and removes the ones where
-- NOT EXISTS fails (already booked and not cancelled).
select to_char(slot_start at time zone 'Europe/London', 'HH12:MI AM') as free_time
from available_slots(
  (select clinic_id from clinic where name = 'Cardiology Clinic'),
  (select staff_id from staff where email = 'doctor1@rowguard.test'),
  -- the next Monday (doctor1 works Mondays at Cardiology)
  current_date + (8 - extract(isodow from current_date)::int)
);

-- Q4. CORRELATED SUBQUERY (EXISTS): which patients a doctor may see.
-- Used by: the RLS rule patient_read (SR2). A doctor sees a patient only if
-- that patient has an appointment with them. This is the same test, run
-- here for doctor1.
select p.full_name, p.nhs_number
from patient p
where exists (
  select 1 from appointment a
  where a.patient_id = p.patient_id
    and a.doctor_id = (select staff_id from staff where email = 'doctor1@rowguard.test')
)
order by p.full_name
limit 20;

-- Q5. VIEW: appointment numbers per clinic, never patient names.
-- Used by: the manager's dashboard (FR7). The view joins clinic to
-- appointment with a LEFT JOIN (so a clinic with no bookings still shows 0)
-- and counts each status with FILTER.
-- The view checks the caller's role itself, so run it TWICE:
--   1. as postgres (the default)  -> 0 rows: the view refuses non-managers
--   2. Role switcher (top right of the SQL Editor) -> "authenticated",
--      impersonate manager1@rowguard.test -> counts per clinic
-- Screenshot both: that pair is the evidence that the view protects itself.
select clinic_name, today, booked, attended, cancelled, no_show
from clinic_appointment_stats
order by clinic_name;
-- To show how the view is built:
-- select pg_get_viewdef('clinic_appointment_stats', true);

-- Q6. JOIN: vital signs for one appointment, with the nurse's name.
-- Used by: Record vital signs (nurse) and Diagnosis (doctor) screens (FR5).
select v.recorded_at at time zone 'Europe/London' as uk_time,
       v.systolic_bp || '/' || v.diastolic_bp     as blood_pressure,
       v.heart_rate, v.temperature_c, v.weight_kg,
       n.full_name as recorded_by
from vital_signs v
join staff n on n.staff_id = v.recorded_by
where v.appointment_id = (
  -- SCALAR SUBQUERY: the first appointment of the seeded patient
  select a.appointment_id from appointment a
  join patient p on p.patient_id = a.patient_id
  where p.nhs_number = '9990000001'
  order by a.starts_at
  limit 1
);

-- Q7. GROUP BY: today's numbers by status.
-- Used by: the Home dashboard tiles (Today, Still to come, Attended, No-show).
select status, count(*) as appointments
from appointment
where (starts_at at time zone 'Europe/London')::date
    = (now() at time zone 'Europe/London')::date
group by status
order by status;

-- Q8. Search with ILIKE: reception's patient search by part of a name.
-- Used by: Book appointment, step 1. The app sends the typed text as a
-- VALUE, so typing  ' or 1=1 --  just searches for that text.
select patient_id, full_name, nhs_number
from patient
where full_name ilike '%' || 'Patient 01' || '%'
order by full_name
limit 20;
