# Welcome to RowGuard, Judy

This guide explains the whole project: what we are building, why, who does what, what is finished, what is coming, and how you can help. Read it once from start to finish, then keep it as a reference. Words in **bold** that you may not know are explained in the glossary at the end (§11).

> **First, a check:** the CN5000 handbook allows teams of 3 to 5, so a 5th member is allowed. Aly is still confirming with the TA and Dr Marwa that you are registered with us. Until it is confirmed in writing, your name cannot go on anything we submit. You can still read, learn and help.

## 1. The project in one minute

We are building **one Android app** (made with Flutter) on **one database** (Supabase, which runs PostgreSQL) for one department of a fictional hospital, **Meadowview Community Hospital**.

The department we asked for first is **Outpatient Appointments**: the part of the hospital where patients book visits, a nurse takes their readings and a doctor sees them. The department is confirmed on **Tue 1 Dec**.

**The security problem we are solving:** the receptionist must book appointments, so they need the patient's name and phone number. But they must **never** see why the patient is coming, their blood pressure or their diagnosis. That is health data, and only the treating doctor and nurse may see it.

The whole project is about making that rule hold **inside the database**, not just by hiding buttons in the app. A hidden button can be bypassed; a rule in the database cannot (§7 explains why).

## 2. Two modules, one project

The same project is marked by two modules. Each tutor marks only their own part, so nothing is marked twice.

| Module | Tutor | What they mark |
|---|---|---|
| CN5000 Database Systems | Dr Moataz Sami (TA: Sarah Hany) | The database: design, tables, SQL, security rules, audit logs, backups |
| CN5009 Mental Wealth | Dr Marwa Soliman (TA: Safwa Ibrahim) | The app, the risk analysis, security policies, testing, accessibility, the presentation |

The final presentation is on **Wed 13 or Thu 14 Jan 2027** (our day is still to be confirmed). In 15 minutes we show the app working live on our database, then answer "red-team" questions: another team and the tutor try to find holes in our design.

The working app is the single biggest item across both modules (10 marks for the app plus 4 for its design and usability).

## 3. Key dates

| Date | What |
|---|---|
| **Mon 30 Nov, 23:59** | Team registration form closes (Aly submits it) |
| **Tue 1 Dec** | Our department is confirmed |
| **Fri 4 Dec, 23:59** | **Phase 1 due**: design only, no app code (16 marks) |
| To be announced | Phase 2: build the database and the first app screens (20 marks) |
| To be announced | Phase 3: security rules, audit logs, backups (20 marks) |
| Week 11 (5–11 Dec) | Practice run of the final demo |
| **Wed 13 or Thu 14 Jan 2027** | **Final (24 marks)**: portfolio due, 15-minute live demo to the tutors, red-team questions |

CN5000 is marked out of 80 in total. Phases 2 and 3 have to be built in December, before the final in January. That is where you will help most.

## 4. The team

| Person | Role | Phase 1 sections they wrote |
|---|---|---|
| Aly | Team lead and database lead | §3 ER model and exposure note; checks every section; uploads |
| Eissa | Flutter (app) lead | §2 use-case diagram, class diagram, wireframes |
| Badrawy | Security lead | §1 asset and risk register; §2 requirements and role table |
| Marwan | Documentation lead and SQL | §4 SQL tables and relational algebra; cover page; puts the report together |
| Judy | To be agreed with Aly once you are confirmed (§9) | none (Phase 1 was written before you joined) |

Every section is credited to a named person on the cover page. In the January defence, anyone can be asked about the sections credited to them. If you can't explain your own section, you lose the marks for it, so we only credit people for work they did and understand.

## 5. Phase 1: what it is and where we are

Phase 1 is the **design**: no app code yet. We hand in one PDF report (`CN5000_Phase1_RowGuard.pdf`) and one `.sql` file. Aly uploads both on Moodle by **Fri 4 Dec, 23:59**.

| Section | What it is | Marks | Status |
|---|---|---|---|
| §1 Asset and risk register | Every piece of data we hold, who owns it, how sensitive it is, and one realistic threat to it | 3 | Written; small wording fixes this week |
| §2 Requirements and role table | What each role can and cannot do, each written as a yes/no test | 3 | Written; one column being added |
| §2 Diagrams and wireframes | A use-case diagram, a class diagram, and 6 sketches of app screens | 3 | Done; labels being extended |
| §3 ER model | The diagram of all tables, with a sensitivity level on every column | 5 | Done; exposure notes being expanded |
| §4 SQL tables | The code that creates the tables with their rules | 4 | Done and tested; comments being added |
| §4 Relational algebra | Three queries written in maths notation, each with its SQL | 2 | Done; one sentence being added |

The tutors' guidance this week showed a few small things markers look for (for example, every screen sketch must say what it must **not** display). We are adding those before Friday.

## 6. Our design, explained

### The six tables

| Table | What it holds | Sensitivity |
|---|---|---|
| `clinic` | Clinic name, room, opening hours | Public / Internal |
| `staff` | Everyone who signs in: name, **role**, whether they are still active | Internal |
| `patient` | NHS number, name, date of birth, phone | Confidential |
| `appointment` | Which patient, which doctor, which clinic, when, and the status (booked, attended, cancelled, no-show) | Confidential |
| `vital_signs` | Blood pressure, heart rate, temperature, weight | **Restricted** |
| `diagnosis` | What the doctor found, and their notes | **Restricted** |

### The five roles

`receptionist`, `doctor`, `nurse`, `manager`, `admin`. These exact spellings are used everywhere: in the requirements, diagrams, screens and SQL.

| Role | Can do | Must never see |
|---|---|---|
| receptionist | Add patients, book appointments, change their status | Diagnoses, vital signs |
| nurse | See today's appointments, record vital signs | Diagnoses and notes |
| doctor | See their own appointments, read vital signs, write diagnoses | Other doctors' patients |
| manager | See appointment numbers per clinic | Patient names, any health data |
| admin | Add staff and give them a role | All patient health data |

### The four sensitivity levels

| Level | Meaning | Example |
|---|---|---|
| Public | Anyone may see it | Clinic name |
| Internal | Any signed-in staff member | Staff names and roles |
| Confidential | Only staff who need it for their job | Patient phone, date of birth |
| Restricted | Health data: only the treating doctor or nurse | Diagnosis, blood pressure |

### The key design decisions, and the reason for each

1. **Health data lives in its own two tables.** An appointment holds no medical information. So the receptionist can be given full access to bookings without any path to a diagnosis.
2. **Everyone who signs in is one row in `staff`, with a `role` column.** There is no separate "doctor" table. The security rules read the role to decide what each person may see.
3. **Staff who leave are switched off, not deleted** (`is_active = false`). Their name stays on the records they wrote, but they can no longer see any data.
4. **Nothing with history can be deleted.** You can't delete a patient who has appointments, or an appointment that has a diagnosis. This stops medical history disappearing by accident.
5. **A doctor can't be double-booked**, but a cancelled slot can be booked again. The database itself refuses the second booking.
6. **Every clinical record says who wrote it and when** (`recorded_by`, `recorded_at`), so we can always prove who changed what.

The ER diagram (`docs/phase1/er-model-sensitivity.png`) shows all of this in one picture, with the sensitivity level beside every column.

## 7. Why the database has to do the security

This is the most important idea in the project, and the tutors stressed it.

- The app does not connect to the database with a password. It sends ordinary web requests carrying a **public key** (the "anon key").
- That key is inside the app on every phone. Anyone can unzip the app and pull the key out in about two minutes.
- With that key, someone can skip our app entirely and ask the database for data straight from a terminal.
- So if the database itself does not refuse, **every patient record leaks**, however good our screens look.

Our defence is **Row-Level Security (RLS)**: rules inside the database that decide, row by row, what each signed-in person may see. RLS is already switched on for every table. With no rules written yet, it shows nobody anything, which is the safe starting point. Phase 3 adds the rules that open up exactly what each role needs.

## 8. What comes next

**Phase 2 (build):** create the tables on Supabase, connect the Flutter app, build sign-in and the main screens, and write the permission matrix (which role can do what to which table).

**Phase 3 (secure):** write the RLS rules, audit logs (a record of every change), database functions, and a tested backup and restore.

**Final:** the portfolio (3,000–4,000 words), a one-page personal reflection from each member, and the live demo with red-team questions.

## 9. What you can do first

**This week (only if Aly sends you the Phase 1 PDF before Friday):** give it a fresh read and send Aly a list of problems.
- Are the 5 role names and 6 table names spelled the same in every section?
- Does every requirement have a C, I or A tag and a yes/no test?
- Is every figure readable, captioned and numbered?
- Does the cover page say who wrote each section?

Someone who didn't write a document catches mistakes the authors miss.

**This weekend: set up your tools.**
- Make a **GitHub account** if you don't have one, and send Aly your username so he can invite you to our private repository, where all our files live.
- Install **Flutter** and **Android Studio**, and get the Android emulator running. Tell Aly early if your laptop can't run it.
- Accept the **Supabase** project invite when Aly sends it. You get an invite, never the keys.

**Then tell Aly two things:**
1. Have you used Flutter or SQL before?
2. Are you stronger at building things or at writing them up?

We need help with app testing (signing in as each role and showing that forbidden actions are refused), accessibility checks, Flutter screens, and written policies. Your answers decide where you fit best.

## 10. Rules everyone follows

1. **Fake data only.** Never use real patient or staff details, not even your own.
2. **Never share the Supabase secret key** (`service_role`): not in chat, code, GitHub or screenshots. It bypasses every security rule. The app only ever uses the public anon key.
3. **The database is the security boundary.** Every table has Row-Level Security switched on.
4. **No SQL built by gluing user input into text.** That is how SQL injection happens.
5. **You must be able to explain everything credited to you.**
6. **Declare any AI use.** If you use an AI tool, tell Marwan what you used it for and what you changed, for the report's AI-use appendix.
7. **Don't share our files, schema or code with other teams.** Discussing ideas is fine; sharing work is an integrity issue.

## 11. Glossary

| Term | Plain meaning |
|---|---|
| Supabase | The online service that hosts our PostgreSQL database and handles sign-in |
| PostgreSQL | The database software. It stores tables and enforces their rules |
| Flutter | The toolkit we use to build the Android app |
| Table, row, column | A table is like a spreadsheet; a row is one record; a column is one field |
| Primary key (PK) | The column that uniquely identifies each row, like an ID number |
| Foreign key (FK) | A column that points to a row in another table (an appointment points to its patient) |
| Constraint / CHECK | A rule the database enforces, e.g. an NHS number must be exactly 10 digits |
| DDL / `.sql` file | The code that creates the tables and their rules |
| ER diagram | A picture of all tables and how they link |
| Use-case diagram | A picture of who (each role) does what in the app |
| Class diagram | The app's view of the data, with what each object can do |
| Wireframe | A simple sketch of an app screen |
| CIA | **C**onfidentiality (the wrong person sees it), **I**ntegrity (it is changed wrongly), **A**vailability (it isn't there when needed) |
| Relational algebra | Maths notation for database queries (σ picks rows, π picks columns, ⋈ joins tables) |
| RLS (Row-Level Security) | Database rules that decide which rows each signed-in user may see or change |
| anon key | The public key inside the app. Anyone can extract it, so it must never be enough on its own |
| service_role key | The secret master key. It bypasses all security and must never leave the Supabase dashboard |
| Red team | People who attack a system on purpose to find its weaknesses |

## 12. Where to find things

All our files are in our private GitHub repository, `rowguard-meadowview` (Aly will invite you). The most useful ones:

| File | What it is |
|---|---|
| `docs/phase1/er-model-sensitivity.png` | The ER diagram, with every column's sensitivity |
| `docs/phase1/exposure-note.md` | Why health data is kept in separate tables |
| `docs/phase1/sensitivity-table.md` | The sensitivity level of every column, as a table |
| `docs/phase1/eissa-brief.md` | The roles, tables and screens in plain words |
| `eissa/e1.zip` | Eissa's diagrams and the 6 screen sketches |
| `badrawy/RowGuard_Phase1_Badrawy_final.docx` | The risk register, requirements and role table |
| `marwan/RowGuard_Phase1.sql` | The SQL that creates our tables |

**Questions:** ask Aly first. For course questions (deadlines, team rules), the CN5000 TA, Sarah Hany, is the first contact (Safwa Ibrahim is the CN5009 TA).
