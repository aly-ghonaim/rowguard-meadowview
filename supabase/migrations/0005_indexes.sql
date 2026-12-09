-- 0005_indexes.sql: Phase 2 indexes, each one for a query the app runs.
-- Evidence: supabase/explain_indexes.sql, run before and after this file
-- on the bulk test data (Seq Scan -> Index Scan).
--
-- Why not index everything: every index makes INSERT/UPDATE slower and
-- uses space, so each one below names the query it speeds up.
--
-- Deliberately NOT indexed:
--   * clinic, staff, clinic_session: a few dozen rows at most; reading the
--     whole table is faster than using an index.
--   * appointment.clinic_id: only used by the manager's statistics view,
--     which counts EVERY appointment anyway, so an index cannot help.
--   * appointment.doctor_id: a doctor's list is also limited to one day,
--     and the starts_at index below already narrows that to a few rows.
--   * patient.nhs_number: already indexed by its UNIQUE constraint (0001).

begin;

-- 1. Today's appointments (every role's main screen, and the dashboard):
--    WHERE starts_at >= <start of today> AND starts_at < <start of tomorrow>.
--    A B-tree keeps starts_at in order, so the database jumps to today and
--    reads only today's rows instead of the whole year.
create index appointment_starts_at_idx on appointment (starts_at);

-- 2. One patient's appointments. Used by the RLS rule that lets a doctor or
--    nurse read a patient (EXISTS appointment WHERE patient_id = ...), and
--    by ON DELETE RESTRICT on the foreign key. PostgreSQL does NOT index
--    foreign keys automatically.
create index appointment_patient_id_idx on appointment (patient_id);

-- 3 and 4. The vital signs and diagnosis screens load rows for ONE
--    appointment (WHERE appointment_id = ...). Same foreign-key reason.
create index vital_signs_appointment_id_idx on vital_signs (appointment_id);
create index diagnosis_appointment_id_idx on diagnosis (appointment_id);

-- 5. Reception's patient search: full_name ILIKE '%text%'. A normal B-tree
--    cannot help when the text can be anywhere in the name (leading %).
--    A trigram index splits names into 3-letter pieces ("pat", "ati", ...)
--    and finds the rows that contain all the pieces of the search text.
create extension if not exists pg_trgm with schema extensions;
create index patient_full_name_trgm_idx
  on patient using gin (full_name extensions.gin_trgm_ops);

commit;
