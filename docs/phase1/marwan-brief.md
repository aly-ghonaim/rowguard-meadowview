# RowGuard Phase 1: Marwan's brief (§4 DDL, relational algebra, cover page, AI appendix, PDF)

**Status: DRAFT, assuming our department is Outpatient Appointments.** If the department email changes that, Aly will tell you. Start now anyway.

## Your deadlines

| What | Send to | When |
|---|---|---|
| §4 DDL (.sql file) + 3 relational algebra queries | Aly | **Thu 26 Nov, 22:00** |
| Fixes from Aly's audit | Aly | Fri 27 Nov, 13:00 |
| Assembled PDF + final .sql | Aly | **Fri 27 Nov, 16:00** |

Aly uploads at 20:00. The hard Moodle deadline is 23:59.

You present §4 in the Week 12 defence, so you must be able to explain every line you write. If something here doesn't make sense, ask Aly before you write it.

---

## Part 1: §4 DDL (4 marks)

**What the marker wants:** SQL `CREATE TABLE` statements with primary keys, foreign keys, NOT NULL, UNIQUE and CHECK. It **must run with zero errors** in PostgreSQL / Supabase.

### Order matters

Create the parent tables first, or the foreign keys fail:

1. `clinic`
2. `staff`
3. `patient`
4. `appointment` (points to patient, staff, clinic)
5. `vital_signs` (points to appointment, staff)
6. `diagnosis` (points to appointment, staff)

### Every column and its rules

Use these exact names. All primary keys are written the same way:
`<table>_id uuid primary key default gen_random_uuid()`

**clinic**

| Column | Type | Rules |
|---|---|---|
| clinic_id | uuid | primary key, default gen_random_uuid() |
| name | text | not null, unique |
| room | text | not null |
| opening_hours | text | not null |

**staff**

| Column | Type | Rules |
|---|---|---|
| staff_id | uuid | primary key, default gen_random_uuid() |
| user_id | uuid | unique (can be empty for now; it links to the login in Phase 2) |
| full_name | text | not null |
| role | text | not null, **CHECK** (see below) |
| is_active | boolean | not null, default true |

**patient**

| Column | Type | Rules |
|---|---|---|
| patient_id | uuid | primary key, default gen_random_uuid() |
| nhs_number | text | not null, unique, **CHECK** (see below) |
| full_name | text | not null |
| date_of_birth | date | not null |
| phone | text | (optional, no rules) |

**appointment**

| Column | Type | Rules |
|---|---|---|
| appointment_id | uuid | primary key, default gen_random_uuid() |
| patient_id | uuid | not null, foreign key → patient(patient_id) **on delete restrict** |
| doctor_id | uuid | not null, foreign key → staff(staff_id) **on delete restrict** |
| clinic_id | uuid | not null, foreign key → clinic(clinic_id) **on delete restrict** |
| starts_at | timestamptz | not null |
| status | text | not null, default 'booked', **CHECK** (see below) |

**vital_signs**

| Column | Type | Rules |
|---|---|---|
| vital_signs_id | uuid | primary key, default gen_random_uuid() |
| appointment_id | uuid | not null, foreign key → appointment(appointment_id) **on delete restrict** |
| recorded_by | uuid | not null, foreign key → staff(staff_id) **on delete restrict** |
| recorded_at | timestamptz | not null, default now() |
| systolic_bp | int | CHECK range (see below) |
| diastolic_bp | int | CHECK range |
| heart_rate | int | CHECK range |
| temperature_c | numeric(3,1) | CHECK range |
| weight_kg | numeric(5,1) | CHECK range |

**diagnosis**

| Column | Type | Rules |
|---|---|---|
| diagnosis_id | uuid | primary key, default gen_random_uuid() |
| appointment_id | uuid | not null, foreign key → appointment(appointment_id) **on delete restrict** |
| recorded_by | uuid | not null, foreign key → staff(staff_id) **on delete restrict** |
| recorded_at | timestamptz | not null, default now() |
| description | text | not null |
| notes | text | (optional) |

### The CHECK rules (copy these exactly)

```sql
-- staff.role: only the 5 roles (Badrawy's FR8)
check (role in ('receptionist', 'doctor', 'nurse', 'manager', 'admin'))

-- patient.nhs_number: exactly 10 digits (Badrawy's FR3)
check (nhs_number ~ '^[0-9]{10}$')

-- appointment.status: only these 4 values
check (status in ('booked', 'attended', 'cancelled', 'no_show'))

-- vital_signs: readings must be humanly possible (stops typos like 1200)
check (systolic_bp between 50 and 300)
check (diastolic_bp between 20 and 200)
check (heart_rate between 20 and 250)
check (temperature_c between 30.0 and 45.0)
check (weight_kg between 0.5 and 500.0)
```

`~` means "matches this pattern". `^[0-9]{10}$` means "from start to end, exactly 10 digits".

### The one tricky line: the doctor's time slot

A doctor can't have two bookings at the same time, **but a cancelled booking must not block the slot** (Badrawy's FR1). A normal UNIQUE can't express that, so it's a separate statement after the `appointment` table:

```sql
create unique index one_patient_per_doctor_slot
  on appointment (doctor_id, starts_at)
  where status <> 'cancelled';
```

`where status <> 'cancelled'` means the rule only counts bookings that are not cancelled.

### Turn on Row-Level Security for every table

Put this at the end of the file. It's our security rule: a table without RLS is readable by anyone who has the app. The access rules themselves come in Phase 3.

```sql
alter table clinic      enable row level security;
alter table staff       enable row level security;
alter table patient     enable row level security;
alter table appointment enable row level security;
alter table vital_signs enable row level security;
alter table diagnosis   enable row level security;
```

### Testing it

- **Don't run it on the team Supabase project.** Aly runs it there on Friday morning.
- If you want to test it yourself first, make your own free Supabase project, open **SQL Editor**, paste the whole file and press **Run**. It should say "Success. No rows returned."
- If you run it twice you'll get "already exists" errors. That's normal; it means the first run worked.
- Write a short comment above each table saying what it's for. It helps you in the defence.

**Quick checks that your constraints work** (run each one alone; each should give an error):

```sql
insert into patient (nhs_number, full_name, date_of_birth)
values ('123456789', 'Test Person', '2000-01-01');   -- 9 digits: must be refused

insert into staff (full_name, role)
values ('Test Person', 'janitor');                   -- not one of the 5 roles: must be refused
```

Fake data only. Never use a real person's name or NHS number.

---

## Part 2: §4 Relational algebra (2 marks)

**What the marker wants:** 3 queries the app needs, each written in relational algebra **and** as the SQL it becomes.

Symbols: **σ** select rows (WHERE) · **π** project columns (SELECT list) · **⋈** join · **−** difference (EXCEPT) · **ρ** rename · **∧** and.

### Q1. Receptionist: today's bookings for one clinic (screen "Today's appointments")

**Algebra:**

π<sub>full_name, starts_at, status</sub> ( σ<sub>clinic_id = c ∧ date(starts_at) = today</sub> (appointment) ⋈<sub>appointment.patient_id = patient.patient_id</sub> patient )

**SQL:**

```sql
select p.full_name, a.starts_at, a.status
from appointment a
join patient p on p.patient_id = a.patient_id
where a.clinic_id = :clinic_id
  and a.starts_at::date = current_date;
```

Why it's a good example: the receptionist gets names and times with no path to any diagnosis.

### Q2. Doctor: vital signs for one of their own appointments (screen "Write diagnosis")

**Algebra:**

π<sub>recorded_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, weight_kg</sub> ( σ<sub>appointment_id = x ∧ doctor_id = d</sub> (appointment) ⋈<sub>appointment.appointment_id = vital_signs.appointment_id</sub> vital_signs )

**SQL:**

```sql
select v.recorded_at, v.systolic_bp, v.diastolic_bp,
       v.heart_rate, v.temperature_c, v.weight_kg
from appointment a
join vital_signs v on v.appointment_id = a.appointment_id
where a.appointment_id = :appointment_id
  and a.doctor_id = :doctor_id;
```

Why it's a good example: `doctor_id = d` is the "own patients only" rule (Badrawy's SR2).

### Q3. Receptionist: which doctors are free at a given time (screen "Book appointment")

**Algebra:**

Doctors ← π<sub>staff_id</sub> ( σ<sub>role = 'doctor' ∧ is_active = true</sub> (staff) )

Busy ← ρ<sub>doctor_id → staff_id</sub> ( π<sub>doctor_id</sub> ( σ<sub>starts_at = t ∧ status ≠ 'cancelled'</sub> (appointment) ) )

Result ← π<sub>staff_id, full_name</sub> ( (Doctors − Busy) ⋈ staff )

**SQL:**

```sql
select s.staff_id, s.full_name
from staff s
join (
  select staff_id from staff
  where role = 'doctor' and is_active = true
  except
  select doctor_id from appointment
  where starts_at = :slot and status <> 'cancelled'
) free on free.staff_id = s.staff_id;
```

Why it's a good example: it uses difference (−, which is `EXCEPT` in SQL), and it matches the cancelled-slot rule in the DDL. The rename (ρ) is needed because difference only works when both sides have the same column name.

**About `:clinic_id`, `:doctor_id`, `:slot`:** these are placeholders. In the app, the values are passed in by the Supabase client as parameters, **never pasted into the SQL as text**. That's what stops SQL injection. To test a query in the SQL Editor, replace the placeholder with a real value in quotes.

---

## Part 3: Cover page

Must contain (unattributed work can't be credited):

- **Team name:** RowGuard
- **Department:** (from Wednesday's email)
- **Module:** CN5000 Database Systems, Phase 1: Conceptual & logical design
- **Every member's full name and student ID** (Aly is collecting these)
- **Who wrote what:**

| Section | Written by |
|---|---|
| §1 Asset & risk register | Badrawy |
| §2 Requirements (C/I/A) + role-to-app-user table | Badrawy |
| §2 Use-case diagram, class diagram, wireframes | Eissa |
| §3 ER model, sensitivity table, exposure note | Aly |
| §4 DDL + relational algebra | Marwan |
| Cover page, AI-use appendix, PDF assembly | Marwan |
| Supabase setup, audit of all sections, SQL run, upload | Aly (team lead) |

---

## Part 4: AI-use appendix

Required because we used AI tools. Any work that isn't declared and can't be explained in the defence is treated as an integrity matter.

- Aly's log is in `docs/ai-use-log.md`. Aly will send it to you.
- **Ask Badrawy and Eissa for theirs** (Badrawy's checklist already says "AI-use note sent to Marwan").
- Add your own, including if you used AI for the DDL or algebra.
- Format: one table, with columns **Date | Tool | What it was used for | What we changed**. The last column matters: it shows we checked and edited the output.

---

## Part 5: Assembling the PDF

**File names:**
- `CN5000_Phase1_RowGuard.pdf`
- `CN5000_Phase1_RowGuard.sql` (the DDL file)

**Order:**

1. Cover page
2. §1 Asset & risk register (Badrawy)
3. §2 Requirements, role-to-app-user table (Badrawy), then use-case diagram, class diagram, wireframes (Eissa)
4. §3 ER diagram, then "Table 3.1: attribute sensitivity" directly under it, then the exposure note (Aly)
5. §4 DDL (paste the SQL into the PDF too, in a monospace font), then the 3 relational algebra queries
6. Appendix: AI use

**Tips:**
- Tables and diagrams count for more than prose. Don't pad.
- Put a caption under each figure and table ("Figure 3.1: ER model").
- Check that every diagram is readable when zoomed in. Blurry screenshots lose marks.
- Before sending, check that the role names (`receptionist`, `doctor`, `nurse`, `manager`, `admin`) and table names are spelled the same in every section.
