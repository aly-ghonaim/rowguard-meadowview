-- ======================================================================
-- RowGuard | Outpatient Appointments | CN5000 Database Systems, Phase 1
-- Section 4: first relational schema (DDL only, no data)
--
-- Target : Supabase (PostgreSQL 15+). Needs PostgreSQL 13+ for
--          gen_random_uuid(). Run the whole file once on a fresh project.
-- Names  : every table and column name comes from the team ER model
--          (section 3). Constraint names follow <table>_<column>_<key|chk|fkey>.
-- Reqs   : FR1-FR8 and SR1-SR11 are the functional and security requirements
--          of section 2 of the report. A comment that starts with one of these
--          IDs names the requirement the rule below it serves. "Phase 3" marks
--          a requirement that RLS policies or triggers will enforce later.
-- Later  : Phase 2 adds indexes. Phase 3 adds RLS policies, GRANT/REVOKE and
--          the triggers marked "Phase 3" below.
--
-- Optional reset for a throw-away test project (this deletes the tables):
--   drop table if exists diagnosis, vital_signs, appointment, patient,
--                        staff, clinic cascade;
-- ======================================================================

begin;

-- 1. clinic ------------------------------------------------------------
create table clinic (
  clinic_id     uuid primary key default gen_random_uuid(),
  name          text not null,
  room          text not null,
  opening_hours text not null,
  -- FR7: one row per clinic name, so the manager's count per clinic is not split.
  constraint clinic_name_key          unique (name),
  -- FR1, FR7: a clinic is chosen when booking and named in the statistics, so
  -- its name, room and opening hours are never blank (the next three rules).
  constraint clinic_name_chk          check (length(btrim(name)) > 0),
  constraint clinic_room_chk          check (length(btrim(room)) > 0),
  constraint clinic_opening_hours_chk check (length(btrim(opening_hours)) > 0)
);

-- 2. staff -------------------------------------------------------------
-- Everyone who signs in is one row here and "role" says what they are.
-- There is no doctor table: a doctor is a staff row whose role is 'doctor'.
create table staff (
  staff_id  uuid primary key default gen_random_uuid(),
  user_id   uuid,
  full_name text not null,
  -- SR6: staff cannot change their own role (Phase 3 policy).
  role      text not null,
  -- false = left or suspended. The row is kept so their name stays on the
  -- records they wrote; Phase 3 RLS shows an inactive account no data.
  -- SR7: deactivated staff see no data after signing in (Phase 3 RLS).
  is_active boolean not null default true,
  -- SR3: one login is one staff row, so Phase 3 RLS knows who is asking.
  constraint staff_user_id_key   unique (user_id),
  -- FR8: the staff member the admin adds has a name.
  constraint staff_full_name_chk check (length(btrim(full_name)) > 0),
  -- FR8: only the five official roles can be stored.
  constraint staff_role_chk      check (role in
    ('receptionist', 'doctor', 'nurse', 'manager', 'admin'))
);

-- user_id links the staff row to the Supabase Auth login. It stays empty until
-- that person gets an account. The foreign key is added only when the Supabase
-- table auth.users exists, so this file also runs on plain PostgreSQL.
do $$
begin
  if to_regclass('auth.users') is not null then
    alter table staff
      add constraint staff_user_id_fkey
      foreign key (user_id) references auth.users (id) on delete restrict;
  else
    raise notice 'auth.users not found: staff.user_id created without its FK';
  end if;
end
$$;

-- 3. patient -----------------------------------------------------------
create table patient (
  patient_id    uuid primary key default gen_random_uuid(),
  nhs_number    text not null,
  full_name     text not null,
  date_of_birth date not null,
  phone         text,
  -- FR3: the NHS number is unique.
  constraint patient_nhs_number_key unique (nhs_number),
  -- FR3: the NHS number is exactly 10 digits.
  constraint patient_nhs_number_chk check (nhs_number ~ '^[0-9]{10}$'),
  -- FR3: a new patient has a name.
  constraint patient_full_name_chk  check (length(btrim(full_name)) > 0),
  -- FR3: the date of birth is a real date, not in the future.
  constraint patient_date_of_birth_chk
    check (date_of_birth between date '1900-01-01' and current_date),
  -- FR3: a phone number, if given, looks like one.
  constraint patient_phone_chk
    check (phone is null or phone ~ '^[+]?[0-9 ]{7,20}$')
);

-- 4. appointment -------------------------------------------------------
-- FR1: the receptionist books an appointment, so a patient, a doctor, a clinic
-- and a start time are all required.
-- Phase 3 trigger: doctor_id must point at a staff row whose role is
-- 'doctor'. A CHECK cannot look at another table, so it cannot do this.
-- This is SR8a: only a staff member with the doctor role can be an appointment's
-- doctor.
create table appointment (
  appointment_id uuid primary key default gen_random_uuid(),
  patient_id     uuid not null,
  doctor_id      uuid not null,
  -- FR7: every appointment belongs to one clinic, so it is counted once.
  clinic_id      uuid not null,
  -- FR2: "today's appointments" is worked out from starts_at.
  starts_at      timestamptz not null,
  status         text not null default 'booked',
  -- FR1: a booking must point at a real patient, doctor and clinic.
  constraint appointment_patient_id_fkey foreign key (patient_id)
    references patient (patient_id) on delete restrict,
  constraint appointment_doctor_id_fkey foreign key (doctor_id)
    references staff (staff_id) on delete restrict,
  constraint appointment_clinic_id_fkey foreign key (clinic_id)
    references clinic (clinic_id) on delete restrict,
  -- FR4: the receptionist marks an appointment booked, attended, cancelled or
  -- no_show, and nothing else.
  constraint appointment_status_chk check (status in
    ('booked', 'attended', 'cancelled', 'no_show'))
);

-- One patient per doctor per time slot (FR1). Cancelled bookings are left
-- out, so a cancelled slot can be booked again. A table UNIQUE constraint
-- cannot have a WHERE, so this is a partial unique index.
create unique index one_patient_per_doctor_slot
  on appointment (doctor_id, starts_at)
  where status <> 'cancelled';

-- 5. vital_signs (vital signs, Restricted) -----------------------------
-- FR5: the nurse records vital signs. SR11: reception, manager and admin cannot
-- read them (Phase 3 RLS).
-- Phase 3 trigger: recorded_by must be a staff row whose role is 'nurse'.
-- This is SR8b: only a staff member with the nurse role can record vital signs.
create table vital_signs (
  vital_signs_id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null,
  -- FR5: the nurse's name (recorded_by) is saved with the readings.
  recorded_by    uuid not null,
  recorded_at    timestamptz not null default now(),
  systolic_bp    int,
  diastolic_bp   int,
  heart_rate     int,
  temperature_c  numeric(3,1),
  weight_kg      numeric(5,1),
  -- FR5: readings belong to one real appointment (so one patient) and one real
  -- staff row.
  constraint vital_signs_appointment_id_fkey foreign key (appointment_id)
    references appointment (appointment_id) on delete restrict,
  constraint vital_signs_recorded_by_fkey foreign key (recorded_by)
    references staff (staff_id) on delete restrict,
  -- FR5 (tag I): only readings a person can have are saved.
  constraint vital_signs_systolic_bp_chk  check (systolic_bp between 40 and 300),
  constraint vital_signs_diastolic_bp_chk check (diastolic_bp between 20 and 200),
  -- FR5: a blood pressure has both numbers, and diastolic is below systolic.
  constraint vital_signs_bp_pair_chk
    check ((systolic_bp is null) = (diastolic_bp is null)),
  constraint vital_signs_bp_order_chk     check (diastolic_bp < systolic_bp),
  -- FR5: the same range rule for heart rate, temperature and weight.
  constraint vital_signs_heart_rate_chk   check (heart_rate between 20 and 300),
  constraint vital_signs_temperature_c_chk
    check (temperature_c between 25.0 and 45.0),
  constraint vital_signs_weight_kg_chk    check (weight_kg between 0.3 and 500),
  -- FR5: a saved row holds at least one reading.
  constraint vital_signs_has_reading_chk
    check (num_nonnulls(systolic_bp, diastolic_bp, heart_rate,
                        temperature_c, weight_kg) > 0)
);

-- 6. diagnosis (Restricted) --------------------------------------------
-- FR6: the doctor records a diagnosis for their own appointment. SR1: reception,
-- nurse, manager and admin cannot read it. SR2: a doctor cannot read another
-- doctor's diagnoses. Both are Phase 3 RLS policies.
-- Kept in its own table so appointment can be given to reception without
-- any path to a diagnosis. Phase 3 trigger: recorded_by must be a staff
-- row whose role is 'doctor'.
-- This is SR8a too: only a staff member with the doctor role can write a diagnosis.
create table diagnosis (
  diagnosis_id   uuid primary key default gen_random_uuid(),
  appointment_id uuid not null,
  -- SR4: who wrote the diagnosis and when. The Phase 3 audit log builds on this.
  recorded_by    uuid not null,
  recorded_at    timestamptz not null default now(),
  description    text not null,
  notes          text,
  -- FR6: a diagnosis belongs to one real appointment and a real staff row.
  constraint diagnosis_appointment_id_fkey foreign key (appointment_id)
    references appointment (appointment_id) on delete restrict,
  constraint diagnosis_recorded_by_fkey foreign key (recorded_by)
    references staff (staff_id) on delete restrict,
  -- FR6: a diagnosis always has a description.
  constraint diagnosis_description_chk check (length(btrim(description)) > 0),
  -- FR6: notes are either empty or have text, never just spaces.
  constraint diagnosis_notes_chk
    check (notes is null or length(btrim(notes)) > 0)
);

-- 7. Row-Level Security ON for every table (project rule 2) --------------
-- With RLS on and no policy yet, the app can read nothing. That is safe by
-- default. Phase 3 adds the policies that open up what each role may see.
-- SR3: no login means no data. With no policies, nobody can read any table yet.
-- SR1, SR2, SR11: the Phase 3 policies keep diagnoses and vital signs from the
-- wrong roles. SR5, SR9, SR10 are about backups, the app and the key, not tables.
alter table clinic      enable row level security;
alter table staff       enable row level security;
alter table patient     enable row level security;
alter table appointment enable row level security;
alter table vital_signs enable row level security;
alter table diagnosis   enable row level security;

commit;

-- Check (read-only): all six rows must show rls_enabled = true.
select tablename, rowsecurity as rls_enabled
from pg_tables
where schemaname = 'public'
  and tablename in ('clinic', 'staff', 'patient',
                    'appointment', 'vital_signs', 'diagnosis')
order by tablename;
