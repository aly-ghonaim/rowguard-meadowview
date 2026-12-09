# RowGuard Phase 1: the whole project in one guide

**Read all of it, not just your part.** In the viva and the red-team questions, the tutor can point at any page and ask any of us. "That's not my section" loses marks: the handbook says if you can't answer questions on work credited to you, you don't get the mark, and the team is judged as a team.

How to use this guide:
- Part 1 is the 2-minute story. Learn it so you can say it without notes.
- Parts 2 to 7 walk through the report section by section.
- Part 8 is the questions we are most likely to be asked, with answers. **Practise these out loud.**
- Part 9 has three things to type live if a tutor says "show me".

---

## Part 1. The 2-minute story

**What we built (on paper, for now).** The database design for the **Outpatient Appointments** department of the fictional Meadowview Community Hospital. Later phases turn it into a Flutter (Android) app on a Supabase (PostgreSQL) database.

**The security problem of our department.** The receptionist books appointments all day, so they need patient names, phone numbers and appointment times. But they must **never** see a diagnosis or vital signs. A doctor must see only their own patients. The manager needs numbers, not names.

**Our main design answer.** Clinical data lives in **its own two tables**, `vital_signs` and `diagnosis`, separate from the booking tables. So we can give reception full access to `patient` and `appointment`, and there is simply no path from those tables to a diagnosis. Later (Phase 3), Row-Level Security in the database enforces who sees which rows, so even a badly built app screen can't leak data.

**What we submitted.** One PDF (19 pages) and one `.sql` file, from Aly on Moodle. Phase 1 is design only: no app code.

**Marks (Moodle note, out of 20):** §1 risk register 3, §2 requirements + role map 3, §2 UML + wireframes 3, §3 ER model 5, §4 DDL 4, §4 relational algebra 2.

---

## Part 2. The team and who wrote what

| Person | Student ID | Role | Wrote |
|---|---|---|---|
| Aly Ghoneim | 24101121 | Team lead, database lead | §3 ER model, sensitivity table, exposure note; Supabase setup; audit; upload |
| Abdallah Elbadrawy | 24102576 | Security lead | §1 risk register; §2 requirements and role table |
| Abdullah Eissa | 24102607 | Flutter app lead | §2 use-case diagram, class diagram, wireframes |
| Marwan Rasim Ali | 24101911 | Documentation lead, SQL | §4 DDL and relational algebra; cover page; AI appendix; PDF assembly |
| Judy Sadek | 24101433 | Reviewer | Final proofread |

If asked **"Which sections did you write?"**, answer with your row above, then explain one decision in it. Don't say "I did a bit of everything".

---

## Part 3. The words you must know

**CIA.** The three ways data can be harmed:
- **C, Confidentiality:** the wrong person **sees** it (receptionist reads a diagnosis).
- **I, Integrity:** data is **changed wrongly** (readings saved to the wrong patient).
- **A, Availability:** data **isn't there** when needed (database down during clinic hours).

**Sensitivity levels** (every column in our ER model has one):

| Level | Who may see it | Example in our design |
|---|---|---|
| Public | Anyone | `clinic.name`, `clinic.opening_hours` (on signs and the website) |
| Internal | Any signed-in staff | IDs, `staff.role`, `appointment.status` |
| Confidential | Only staff who need it for their job | Patient name, NHS number, date of birth, phone; which clinic a patient attends |
| Restricted | Only the treating clinician | All of `vital_signs` readings and `diagnosis` text |

**Other words:**
- **Primary key (PK):** the column that uniquely names a row. Ours are all `<table>_id uuid`.
- **Foreign key (FK):** a column that points at a row in another table, e.g. `appointment.patient_id` → `patient`. The database refuses a pointer to a row that doesn't exist.
- **Constraint:** a rule the database enforces on every insert or update (NOT NULL, UNIQUE, CHECK, FK).
- **RLS, Row-Level Security:** database rules that decide which **rows** each user may read or change. Turned on in Phase 1, policies written in Phase 3.
- **Supabase keys:** the `anon` (public) key goes in the app and obeys RLS. The `service_role` key **bypasses all RLS**; it must never be in the app, GitHub, a screenshot or a chat.
- **UUID:** a random 128-bit ID like `3f2a…`. Not guessable, so nobody can try "patient 1, 2, 3…" (that attack is called IDOR/BOLA). RLS is still the real protection.

---

## Part 4. The design: roles and tables

### The 5 roles (exact names, lowercase, used everywhere)

| Role | Can see | Can change | Can never see |
|---|---|---|---|
| receptionist | Patient details, appointments | Patients, appointments | Diagnoses, vital signs |
| doctor | Own patients' full records | Own diagnoses and notes | Other doctors' patients |
| nurse | Today's appointments, vital signs | Vital signs | Diagnoses, notes |
| manager | Appointment numbers, clinics | Clinic details | Patient names, vital signs, diagnoses |
| admin | Staff list | Staff and roles | All patient health data |

**How the database knows someone's role:** every signed-in person is one row in `staff`. `staff.role` says which of the 5 roles they are, and `staff.is_active` must be true. The login (Supabase Auth) is linked by `staff.user_id`.

### The 6 tables

| Table | What it holds | Key columns | Highest level |
|---|---|---|---|
| `clinic` | The outpatient clinics | name (unique), room, opening_hours | Internal (name is Public) |
| `staff` | Everyone who signs in | user_id, full_name, role, is_active | Internal |
| `patient` | Patient identity | nhs_number (unique, 10 digits), full_name, date_of_birth, phone | Confidential |
| `appointment` | Bookings | patient_id, doctor_id, clinic_id, starts_at, status | Confidential |
| `vital_signs` | Nurse's readings | appointment_id, recorded_by, recorded_at, BP, heart rate, temperature, weight | **Restricted** |
| `diagnosis` | Doctor's diagnosis | appointment_id, recorded_by, recorded_at, description, notes | **Restricted** |

**Relationships:** a patient has many appointments; a clinic holds many appointments; a doctor (staff) has many appointments; an appointment can have many vital-sign readings and diagnoses; a nurse records many readings; a doctor writes many diagnoses.

**`appointment.status`** is one of: `booked`, `attended`, `cancelled`, `no_show`.

---

## Part 5. Section by section

### §1 Asset and risk register (Badrawy)

A table of **14 data assets**. For each: owner, sensitivity, the CIA property at risk, a threat, and why it matters. The threats are written as **someone doing something** (e.g. "An attacker encrypts the database with ransomware"), because a threat is an actor, not a vague bad thing.

It includes **app-side threats**, which the handbook says markers look for:
- a lost phone left unlocked (asset 5),
- two nurses sharing one login (asset 10),
- the Supabase secret key leaked in code or a screenshot (asset 12).

Two availability (A) threats: an attacker floods the database in clinic hours (7), ransomware on the whole database (14).

### §2 Requirements and role table (Badrawy)

- **8 functional requirements (FR1–FR8):** what each role does. E.g. FR1: receptionist books an appointment, same doctor can't be double-booked.
- **12 security requirements (SR1–SR11, with SR8a and SR8b):** e.g. SR1: receptionist, nurse, manager and admin can't read diagnoses.
- Every requirement has **a tag (C, I or A)** and **a yes/no test**, e.g. "Enter a 9-digit NHS number. Is it refused?"
- Every requirement names **an actor, an action and an object** (who does what to which data).
- The **role-to-app-user table** maps each hospital role to its app user and has the "How the database knows" column (`staff.role = 'nurse'` and `staff.is_active = true`).

### §2 UML and wireframes (Eissa)

- **Use-case diagram:** the actors are the 5 roles; each use case is one FR; every actor signs in first. The receptionist has no use case that reaches vital signs or diagnoses.
- **Class diagram:** exactly one class per table, same names and columns. **No "User", "Admin" or "Doctor" class**, because a doctor is just a staff row with role 'doctor'.
- **6 wireframes + a spare Sign in screen.** Each is labelled with its role, the tables it reads and writes, and what it must NOT display:

| Screen | Role | Reads | Writes | Must NOT display |
|---|---|---|---|---|
| 1. Add staff | admin | staff | staff | any patient health data |
| 2. Book appointment | receptionist | patient, staff (doctors), clinic | patient, appointment | diagnosis, vital_signs |
| 3. Today's appointments | doctor (own), nurse | appointment, patient (name only) | nothing | diagnosis, vital_signs; any patient detail but the name |
| 4. Record vital signs | nurse | appointment, patient (name) | vital_signs | diagnosis; DOB and NHS number |
| 5. Write diagnosis | doctor | appointment, patient, vital_signs | diagnosis | any other diagnosis |
| 6. Clinic statistics | manager | appointment, clinic (counts) | nothing | patient names, diagnosis, vital_signs |

The "Must NOT display" line becomes a database permission in Phase 3.

### §3 ER model and exposure note (Aly)

- The ER diagram marks **every attribute** with its sensitivity level.
- Some things are **Public** on purpose (clinic name, opening hours). The handbook warns that "nothing Public" looks like the job wasn't done.
- **Tricky one:** `appointment.clinic_id` and `starts_at` are **Confidential**, not Internal. Knowing a named patient goes to, say, a cancer clinic reveals their condition without any diagnosis.
- **The exposure note** lists every Confidential and Restricted column, who may read it, and why. Highlights:
  - NHS number: receptionist and the patient's own doctor only (it links every NHS record a person has).
  - Phone: receptionist only (only reception contacts patients).
  - Vital signs: the nurse who recorded them and the doctor of that appointment.
  - Diagnosis: **only the doctor of that appointment**; not even the nurse.
  - Health data is **special category data under UK GDPR (Article 9)**.

### §4 SQL DDL (Marwan, corrections by Aly)

The file builds the 6 tables. It **ran on Supabase with no errors** and RLS is on for all 6 tables (screenshot: 6 rows, all `true`). Every constraint was also re-tested with a bad value, and the database refused each one.

The rules worth knowing:

| Rule | What it stops | Bad value refused |
|---|---|---|
| `staff_role_chk` | a role outside the 5 | role = 'cleaner' |
| `patient_nhs_number_chk` | NHS number not exactly 10 digits | '12345' |
| `patient_nhs_number_key` | two patients with one NHS number | a duplicate |
| `patient_date_of_birth_chk` | birth date in the future or before 1900 | tomorrow |
| `one_patient_per_doctor_slot` | double-booking a doctor | same doctor, same time |
| `appointment_status_chk` | a status outside the 4 | 'maybe' |
| `vital_signs_*_chk` | impossible readings | 99.9 °C, heart rate 5, 120 over 130 |
| `vital_signs_has_reading_chk` | an empty readings row | all five readings empty |
| FKs with `ON DELETE RESTRICT` | deleting a patient who has appointments | delete refused |
| RLS on, no policies | the app reading anything yet | anon reads 0 rows |

Three design points everyone should be able to explain:
1. **The double-booking rule is a partial unique index**, `unique (doctor_id, starts_at) where status <> 'cancelled'`. A normal UNIQUE constraint can't have a WHERE, and we need cancelled bookings to free their slot.
2. **Every FK is `ON DELETE RESTRICT`:** deleting a patient or appointment can't silently wipe clinical history.
3. **The FK from `staff.user_id` to Supabase's `auth.users` is only added if that table exists**, so the file also runs on plain PostgreSQL.

What a CHECK **can't** do, and is therefore left to Phase 3 triggers: make sure `doctor_id` points at a staff row whose role is doctor. A CHECK only sees its own row, not another table. We tested it, and the report honestly says a receptionist's ID is accepted as a doctor today.

### §4 Relational algebra (Marwan)

| Symbol | Means | SQL |
|---|---|---|
| σ (sigma) | pick rows matching a condition | WHERE |
| π (pi) | keep only some columns | the SELECT list |
| ⋈ | join on the matching key | JOIN … ON |
| ⟕ | left outer join (keep left rows with no match) | LEFT JOIN |
| γ (gamma) | group and count | GROUP BY, COUNT |

γ and ⟕ are **extended** relational algebra, not the pure kind. The report says so.

The three queries are queries **our app runs**, each tied to a screen:
1. **Today's booked appointments (nurse, screen 3, FR2).** Joins appointment and patient, keeps only the name. "Today" is worked out in London time because `starts_at` is stored in UTC.
2. **Vital signs of the appointment the doctor opened (doctor, screen 5, FR6).** The doctor sees the readings before writing the diagnosis.
3. **Appointments per clinic (manager, screen 6, FR7).** Groups by clinic and counts. It **never touches `patient`**, so no name can reach the manager. The left join shows clinics with 0 appointments.

In the app, these go through the Supabase client with parameters, **never SQL built from strings** (that's how SQL injection happens).

---

## Part 6. AI use: what to say

Every member declared their AI use in the appendix. If asked, be calm and specific:

> "We used AI as drafting support and to check our work. The decisions were ours. For example, [one decision from your section]. We checked everything against our ER model and requirements, and we ran and tested the SQL ourselves."

Don't deny using AI, and don't claim AI did everything. Be ready to explain any line in your section without notes. That is what the "integrity matter" rule is really about.

---

## Part 7. What comes next

| Phase | Due | What |
|---|---|---|
| Phase 2: Implementation | TBA | Normalise to 3NF/BCNF, indexes with EXPLAIN evidence, views, permission matrix, Supabase login and first Flutter screens |
| Phase 3: Security | TBA | RLS policies, GRANT/REVOKE, PL/pgSQL functions, audit triggers, encryption, backup and restore |
| Final | 13 or 14 Jan 2027, Lab 323 | Portfolio + 15-minute live demo + red-team questions; everyone presents their part |

Everyone installs Flutter and Android Studio this weekend. Tell Aly if your laptop can't run the emulator.

---

## Part 8. Questions we will probably be asked

**Why is the diagnosis a separate table, not a column you hide?**
Hiding a column in the app only hides it on the screen; anyone with the API key could still ask the database for it. A separate table can be locked in the database itself. Reception gets full access to `appointment` and has no path to `diagnosis` at all.

**Why is there no doctor table?**
A doctor is a staff member with `role = 'doctor'`. One `staff` table with a role column means one login system and one place to change someone's role. The cost: a CHECK can't make `doctor_id` point at a doctor, so a Phase 3 trigger does it.

**Why do staff who leave get `is_active = false` instead of being deleted?**
Their name must stay on the diagnoses and readings they wrote (integrity, audit). Deleting them would break those records. RLS will show an inactive account no data.

**Why `ON DELETE RESTRICT` everywhere?**
So deleting a patient or an appointment can't silently erase medical history. You must deal with the children first, deliberately.

**Why is `appointment.clinic_id` Confidential?**
Which clinic someone attends can reveal their condition, even with no diagnosis.

**Why UUIDs instead of 1, 2, 3?**
They can't be guessed, so an attacker can't walk through records by counting. RLS is the real lock; UUIDs just make guessing useless.

**What does RLS do right now?**
It's on for every table with no policies, so through the app (anon key) nobody can read or write anything. Safe by default. Phase 3 adds policies that open up exactly what each role needs.

**USING or WITH CHECK?** (Phase 3, but they ask it)
`USING` decides which existing rows you can **see, update or delete**. `WITH CHECK` decides whether a **new or changed** row is allowed. Example: a doctor's diagnosis policy uses `USING` to show only their own patients, and `WITH CHECK` to stop them saving a diagnosis under someone else's name.

**Can a user change their own role to doctor?**
That's threat 9 and SR6. Right now no one can update anything through the app (RLS, no policies). In Phase 3 the policy on `staff` lets only the admin change `role`.

**Can someone change `recorded_by` to blame another person?**
Phase 3: a `WITH CHECK` rule forces `recorded_by` to be the signed-in staff member, and an audit trigger logs every change (SR4).

**Is the `service_role` key in your GitHub history?**
No. Phase 1 has no app code and no keys. We checked the full git history: no key appears. The app will only ever use the anon key, and `.env` is in `.gitignore`.

**Why is one of the relational algebra operators "extended"?**
γ (grouping) and ⟕ (left outer join) aren't in Codd's original algebra; they're extensions that SQL needs for GROUP BY and LEFT JOIN.

**Why does Query 1 use Europe/London?**
`starts_at` is stored as an exact moment in UTC. "Today" has to mean today at the hospital, or appointments near midnight land on the wrong day.

**Why are the readings ranges what they are?** (e.g. heart rate 20–300)
They catch typing slips (5 instead of 50, 99.9 °C) while still allowing every real reading, including extreme ones.

**What would you change if you had more time?**
Add the doctor/nurse role checks as triggers now instead of Phase 3, and add an audit table early. (Both are planned.)

---

## Part 9. "Show me" live in Supabase

Open Supabase → SQL Editor → New query. These are safe: they are refused, so nothing is saved.

**Show me a refusal (NHS number must be 10 digits):**
```sql
insert into patient (nhs_number, full_name, date_of_birth)
values ('12345', 'Test Patient 99', '2000-01-01');
```
Expected: an error naming `patient_nhs_number_chk`.

**Show me the role rule:**
```sql
insert into staff (full_name, role) values ('Test Person', 'cleaner');
```
Expected: an error naming `staff_role_chk`.

**Show me RLS is on for every table:**
```sql
select tablename, rowsecurity as rls_enabled
from pg_tables
where schemaname = 'public'
order by tablename;
```
Expected: 6 rows, all `true`.

**"Change this constraint now"** (e.g. allow patients born from 1890):
```sql
alter table patient drop constraint patient_date_of_birth_chk;
alter table patient add constraint patient_date_of_birth_chk
  check (date_of_birth between date '1890-01-01' and current_date);
```
Say: "In the project this goes in a new numbered migration file; we never edit an old one."

The SQL Editor runs as the database owner, which skips RLS. So refusals you see there come from **constraints**. To show RLS refusing someone, you need the app or the anon key (Phase 3 demo).
