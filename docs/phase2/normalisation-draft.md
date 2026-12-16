# Normalisation (section 2): DRAFT for Aly

> **Aly: read this first, then delete this box.**
> - This is a draft. Rewrite it in your own words before it goes to Marwan, because you'll be questioned on every line in January.
> - The four evidence queries are in `supabase/normalisation_evidence.sql`. Run each one on its own in the Supabase SQL Editor and screenshot it. Name the screenshots Figure N1–N4.
> - The viva questions you're most likely to get are in 2.5.

## 2.1 Method

For each table we listed its **candidate keys** and its **functional dependencies (FDs)**, then checked the normal forms in order:

- **1NF:** one value per cell, and no repeating groups.
- **2NF:** no non-key column depends on only part of a composite key.
- **3NF:** no non-key column depends on another non-key column (no transitive dependency).
- **BCNF:** the left side of every FD is a candidate key.

Every table has a surrogate primary key (`<table>_id uuid`). The real-world keys are also enforced with `UNIQUE`, so the database itself rejects a second patient with the same NHS number. Figure N1 (query E1) lists every key the database enforces.

## 2.2 The fix: free-text opening hours broke 1NF

In Phase 1, `clinic` had a free-text column `opening_hours`:

| clinic_id | name | room | opening_hours |
|---|---|---|---|
| … | Cardiology Clinic | Room 1.04 | `Mon-Fri 09:00-17:00` |
| … | Dermatology Clinic | Room 2.11 | `Mon-Thu 09:00-16:00` |

**Why this broke 1NF:** one cell held many facts: a range of days, a start time and an end time. The database couldn't see inside the text, and that caused three problems:

1. **The rule couldn't be enforced.** Nothing stopped a booking at 03:00 on a Sunday, because the database couldn't compare a booking time with a piece of text.
2. **Update anomaly.** Changing one day's hours meant rewriting the whole string. A typo like `Mon-Fir` was silently accepted.
3. **It recorded the wrong thing.** Hours belong to *a doctor working in a clinic on a day*, not to the clinic. Two doctors in the same clinic on different days could not be represented at all.

**The fix (migration `0004_clinic_sessions.sql`):** the repeating group became its own table, with one row per session. `opening_hours` was dropped from `clinic` (Figure N3, query E3).

| Table | Columns |
|---|---|
| `clinic` | `clinic_id`, `name`, `room` |
| `clinic_session` | `session_id`, `clinic_id` → clinic, `doctor_id` → staff, `weekday` (1–7), `starts`, `ends` |

Every value is now atomic and typed (`smallint`, `time`), so the database can check it:

- `CHECK (ends > starts)`;
- times on the 30-minute grid;
- `UNIQUE (doctor_id, weekday, starts)`;
- a trigger that refuses overlapping sessions for the same doctor;
- a trigger on `appointment` that refuses any booking outside a session.

The question the text couldn't answer, "who works on Monday at 17:00, and where?", is now a simple query (Figure N4, query E4).

## 2.3 Functional dependencies, table by table

| Table | Candidate keys | Functional dependencies | NF | Why it holds |
|---|---|---|---|---|
| `clinic` | {clinic_id}, {name} | clinic_id → name, room; name → clinic_id, room | BCNF | `room` determines nothing: two clinics may share a room at different times, so it is not a key and nothing depends on it |
| `staff` | {staff_id}, {email}, {user_id} | staff_id → full_name, role, is_active, email, user_id; email → staff_id; user_id → staff_id | BCNF | `role` and `full_name` determine nothing, because many staff share a role and two people can share a name. (`email` and `user_id` are UNIQUE but may be empty until a login is linked) |
| `patient` | {patient_id}, {nhs_number} | patient_id → nhs_number, full_name, date_of_birth, phone; nhs_number → patient_id | BCNF | Age is **not** stored; it is worked out from `date_of_birth`, so it can never go out of date |
| `clinic_session` | {session_id}, {doctor_id, weekday, starts} | session_id → clinic_id, doctor_id, weekday, starts, ends; doctor_id, weekday, starts → clinic_id, ends | BCNF | 2NF on the composite key: `clinic_id` does not depend on `doctor_id` alone (Test Doctor 01 works in all three clinics) or on `weekday` alone |
| `appointment` | {appointment_id}; {doctor_id, starts_at} for live bookings | appointment_id → patient_id, doctor_id, clinic_id, starts_at, status | BCNF | Only foreign keys are stored. The patient's name, the doctor's name and the room are **not** copied in, so a name change is one update in one row |
| `vital_signs` | {vital_signs_id} | vital_signs_id → appointment_id, recorded_by, recorded_at, the 5 readings | BCNF | No `patient_id` column: storing it would create the transitive dependency vital_signs_id → appointment_id → patient_id. The patient is reached through the appointment |
| `diagnosis` | {diagnosis_id} | diagnosis_id → appointment_id, recorded_by, recorded_at, description, notes | BCNF | Same reasoning as `vital_signs` |

**Result: all 7 tables are in BCNF** (which implies 3NF).

## 2.4 Why clinical data is in separate tables

Vital signs and diagnoses could have been columns on `appointment`. We kept them separate for two reasons:

1. **Normalisation.** A nurse can take several sets of readings in one appointment, and a doctor can add more than one diagnosis. As columns on `appointment` they would form a repeating group (`bp_1`, `bp_2`, …), which breaks 1NF.
2. **Security.** Diagnosis is Restricted health data. In its own table, Row-Level Security refuses the receptionist **the whole table**, not just some columns. That is how requirement SR1 is met: receptionists, nurses, managers and admins have no path to any diagnosis.

## 2.5 Questions to expect in the viva

**"Isn't `appointment.clinic_id` redundant? The schedule already tells you which clinic a doctor is in at that time."**

- At booking time, yes: the trigger `check_appointment_slot` refuses a booking whose clinic doesn't match the doctor's session.
- But the manager can change the schedule later, and an appointment is a historical fact: *where this patient was booked*. If `clinic_id` were worked out from today's schedule, changing next month's rota would rewrite last month's appointments. So `clinic_id` depends only on `appointment_id`: it was decided once, when the booking was made.
- Among live bookings, `(doctor_id, starts_at)` is also a key, enforced by the unique index `one_patient_per_doctor_slot` (Figure N2, query E2). So even the FD *doctor_id, starts_at → clinic_id* has a key on its left side for live rows.

**"Why use uuid keys instead of the NHS number?"**

- The NHS number is Confidential. As a primary key it would be copied into every row that references the patient, and into URLs and logs.
- A uuid carries no meaning and can't be guessed.
- The NHS number is still enforced as a candidate key with `UNIQUE`.

**"Did you denormalise anything for speed?"**

- No.
- The manager's per-clinic counts are calculated by the view `clinic_appointment_stats` when it is read, not stored. A stored count could go out of date.
- Speed comes from indexes instead (see the Indexes section).

## Figures to take (Supabase SQL Editor, `supabase/normalisation_evidence.sql`)

| Figure | Query | Shows |
|---|---|---|
| N1 | E1 | Every primary key and UNIQUE key: the candidate keys in 2.3 |
| N2 | E2 | The partial unique index: one live booking per doctor per time |
| N3 | E3 | `clinic` now has no `opening_hours` column |
| N4 | E4 | "Who works Monday 17:00?", which the old text column could not answer |
