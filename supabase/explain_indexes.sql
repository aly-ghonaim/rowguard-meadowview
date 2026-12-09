-- explain_indexes.sql: index evidence for the Phase 2 report.
-- The Supabase SQL Editor only shows the LAST result, so run ONE query at a
-- time: highlight it, then press Run (it runs only the highlighted text).
--
-- Steps:
--   1. bulk_test_data.sql (once)
--   2. each query below -> screenshot "BEFORE": look for "Seq Scan"
--   3. migrations/0005_indexes.sql
--   4. each query below again -> screenshot "AFTER": look for "Index Scan"
--      or "Bitmap Index Scan" and the index name, and compare Execution Time
--
-- These are the same queries the app sends (as the database owner, so RLS
-- does not change the plan).

-- Q1. Today's appointments (Today's list + dashboard)  -> appointment_starts_at_idx
explain analyze
select appointment_id, starts_at, status
from appointment
where starts_at >= date_trunc('day', now() at time zone 'Europe/London') at time zone 'Europe/London'
  and starts_at <  (date_trunc('day', now() at time zone 'Europe/London') + interval '1 day') at time zone 'Europe/London'
order by starts_at;

-- Q2. Reception's patient search by part of a name  -> patient_full_name_trgm_idx
explain analyze
select patient_id, full_name, nhs_number
from patient
where full_name ilike '%Patient 04321%'
order by full_name
limit 20;

-- Q3. One patient's appointments (RLS patient rule)  -> appointment_patient_id_idx
explain analyze
select appointment_id, starts_at, status
from appointment
where patient_id = (select patient_id from patient where nhs_number = '9980004321');

-- Q4. Vital signs for one appointment (vital signs + diagnosis screens)  -> vital_signs_appointment_id_idx
explain analyze
select recorded_at, systolic_bp, diastolic_bp, heart_rate
from vital_signs
where appointment_id = (select appointment_id from appointment
                        where patient_id = (select patient_id from patient where nhs_number = '9980004321')
                        limit 1);
