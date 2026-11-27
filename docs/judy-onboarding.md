# Welcome to RowGuard, Judy

This page is your starting point: what we are building, who does what, where things are, and what you can do first.

> **First, a check:** the CN5000 brief says teams have 3 or 4 members, and you would be our 5th. Aly is confirming with the TA (Safwa Ibrahim) and Dr Marwa. Until that's confirmed in writing, your name can't go on a submission.

## 1. The project

We are building one Android app (Flutter) on one database (Supabase, which is PostgreSQL) for the **Outpatient Appointments** department of a fictional hospital, Meadowview Community Hospital.

It is a joint project, marked by two modules:

| Module | Tutor | What they mark |
|---|---|---|
| CN5000 Database Systems | Dr Moataz Samy (TA: Safwa Ibrahim) | The database: design, SQL, security rules, backups |
| CN5009 Mental Wealth | Dr Marwa | The app, risk analysis, policies, testing, the presentation |

**The security problem we solve:** a receptionist must manage bookings without ever seeing a patient's diagnosis. Health data (diagnoses and vital signs) lives in its own tables, and the database itself blocks anyone who shouldn't see it. Hiding a button in the app is not enough.

## 2. The team

| Person | Role |
|---|---|
| Aly | Team lead and database lead |
| Eissa | Flutter (app) lead: diagrams, screens |
| Badrawy | Security lead: risks, requirements, permissions |
| Marwan | Documentation lead and SQL helper: report assembly |
| Judy | To be decided with Aly once you're confirmed (see §6) |

## 3. Key dates

| Date | What |
|---|---|
| Fri 27 Nov, 23:59 | Phase 1 (design) due. Almost done, so you don't need to write anything for it |
| TBA | Phase 2: build the database and the first app screens |
| TBA | Phase 3: security rules, audit logs, backups |
| Week 11 (5–11 Dec) | Practice demo |
| Week 12 (12–18 Dec) | Live demo to both tutors, plus questions from another team |
| Fri 18 Dec, 23:59 | Final portfolio due |

Phases 2 and 3 have to fit into about three weeks, so that's where you'll help most.

## 4. The design in one minute

Six tables:

| Table | Holds | Sensitivity |
|---|---|---|
| `clinic` | Clinic name, room, opening hours | Public / Internal |
| `staff` | Everyone who signs in, with a `role` and `is_active` | Internal |
| `patient` | NHS number, name, date of birth, phone | Confidential |
| `appointment` | Who, which doctor, which clinic, when, status | Confidential |
| `vital_signs` | Blood pressure, heart rate, temperature, weight | **Restricted** |
| `diagnosis` | Description and notes | **Restricted** |

Five roles: `receptionist`, `doctor`, `nurse`, `manager`, `admin`. Use these exact names everywhere.

## 5. Rules everyone follows

1. **Fake data only.** Never use real patient or staff details.
2. **Never share the Supabase secret (`service_role`) key**: not in chat, code, GitHub or screenshots. The app only ever uses the public `anon` key.
3. **The database is the security boundary.** Every table has Row-Level Security switched on.
4. **No SQL built by gluing strings together.** It opens the door to SQL injection.
5. **You must be able to explain everything credited to you.** In the Week 12 defence, anyone can be asked about their own section. If you can't explain it, you lose the marks for it.
6. **Declare any AI use.** Tell Marwan what you used it for and what you changed, for the AI-use appendix.

## 6. What to do first

**Tonight (only if Aly sends you the Phase 1 PDF):** give it a fresh read and send Aly a list of problems.
- Are the 5 role names and 6 table names spelled the same in every section?
- Does every requirement have a C, I or A tag and a yes/no test?
- Is every figure readable, captioned and numbered?
- Does the cover page say who wrote each section?

**This weekend:**
- Install Flutter and Android Studio, and get the Android emulator running. Tell Aly early if your laptop can't run it.
- Accept the Supabase project invite from Aly. You'll get an invite only, never the keys.
- Read the documents in §7.

**Then tell Aly two things:**
1. Have you used Flutter or SQL before?
2. Are you stronger at building things or at writing them up?

We still need help with app testing (signing in as each role and showing that forbidden actions are refused), accessibility checks, and Flutter screens. Your answers decide where you fit.

## 7. What to read

Aly will send you these files.

| File | Why |
|---|---|
| `docs/phase1/eissa-brief.md` | The roles, tables and app screens in plain words |
| `docs/phase1/exposure-note.md` | Why health data is kept in separate tables |
| `docs/phase1/sensitivity-table.md` | The sensitivity level of every column |
| Eissa's wireframes (ask Aly) | What each screen looks like and who uses it |

Questions go to Aly first. For course questions (deadlines, team rules), the TA, Safwa Ibrahim, is the first contact.
