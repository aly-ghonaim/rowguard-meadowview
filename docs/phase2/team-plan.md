# RowGuard Phase 2: team plan (Wed 9 Dec)

Phase 2 is due **Wed 16 Dec, 23:59** on Moodle. We upload on **Tue 15 Dec at 20:00**, so we have a full day spare if something goes wrong. Please do your part by the time shown and reply "done" in the group.

Every file named below is in our private GitHub repo, `rowguard-meadowview`.

## 1. What we hand in (3 files)

| File | What it is | Who puts it together |
|---|---|---|
| `CN5000_Phase2_RowGuard.pdf` | The report: every section below, a screenshot of every app screen, a cover page | Marwan |
| `CN5000_Phase2_RowGuard.sql` | The whole database (tables, security rules, indexes) plus the queries | Aly |
| `RowGuard_app.zip` | The Flutter project, with the `build` folder deleted | Aly |

**Cover page:** team name, department (Outpatient Appointments), every member's name and student ID, and **which section each person wrote**. Work that isn't credited to a name gets no marks.

## 2. What is already done ✅

- **Database:** all 7 tables, security rules (RLS) for every role, clinic schedules, the booking rules, and indexes. An automatic test signs in as every role and checks what each one can and can't see. It passes.
- **App:** login, a dashboard for each role, Today's appointments (colour-coded by clinic), Book appointment, New patient, Record vital signs (nurse), Diagnosis (doctor), sign-out.
- **Security fix:** public sign-ups are turned off, so only the admin can create logins.

Still being built by Aly this week: the manager's Clinic statistics screen and the admin's Add staff screen.

## 3. Who does what, at a glance

| Person | Writes this section of the report | Send to | By |
|---|---|---|---|
| Aly | Normalisation; Indexes with EXPLAIN; last 2 screens; the `.sql` file and the zip | Marwan (sections) | Sat 12 Dec, 22:00 |
| Eissa | The app: screen map and a screenshot of every screen | Marwan | Sat 12 Dec, 22:00 |
| Badrawy | Roles and permission matrix; SQL injection defence | Marwan | Sat 12 Dec, 22:00 |
| Marwan | Schema and constraints; Queries (joins, subqueries, views); puts the whole report together | Aly | Sun 13 Dec, 22:00 |
| Judy | Test log (each role: what works and what is refused); proofread | Marwan (test log), Aly (proofread) | Sun 13 Dec, 20:00 / Mon 14 Dec, 18:00 |

**In January, the tutor can ask you about any section with your name on it.** If you can't explain it, you lose those marks. Write in your own words and ask Aly about anything you don't understand **before** you send it.

---

## 4. Each person in detail

### Aly (team lead, database)

1. **Thu 10 Dec:** run the index evidence in Supabase. The steps are at the top of `supabase/explain_indexes.sql`: load the bulk test data, take 4 "before" screenshots, run `0005_indexes.sql`, take 4 "after" screenshots.
2. **Thu 10 Dec:** send the permission-matrix draft to Badrawy and the queries file to Marwan.
3. **Fri 11 Dec:** finish the Clinic statistics (manager) and Add staff (admin) screens.
4. **Sat 12 Dec, 22:00:** send Marwan two sections:
    - **Normalisation:** the functional dependencies for each table, why each table is in 3NF/BCNF, and our real fix: free-text `opening_hours` broke 1NF, so it became the `clinic_session` table.
    - **Indexes:** a table of each index, the app query it speeds up, and the before/after screenshots with times. Also list the columns we chose **not** to index, and why.
5. **Mon 14 Dec:** check the full draft. Build the final `.sql` file and the zip.
6. **Tue 15 Dec, 20:00:** upload all 3 files.

### Eissa (Flutter lead): section "The app"

1. **Thu 10 Dec:** get the app running on your emulator. Aly will send you the app settings file and the test logins **privately** (never in the group chat).
2. **Take a screenshot of every screen.** Sign in as each role: receptionist, doctor, nurse, manager, admin. About 10 screens in total.
3. **Write the screen map:** one table row per screen with these columns:

   | Screen | Role that uses it | What it does | Tables it reads | Tables it writes | Requirement (FR/SR) |
   |---|---|---|---|---|---|

4. **Write half a page: what changed from your Phase 1 wireframes, and why.** For example:
    - booking now goes clinic → doctor → day → free time, so doctors with the same name can't be mixed up;
    - Home is now a dashboard;
    - each clinic has its own colour.
5. **Update the class diagram:** add `clinic_session` and remove `opening_hours` from `clinic`.
6. **Send to Marwan by Sat 12 Dec, 22:00.**

### Badrawy (security lead): sections "Roles and permission matrix" and "SQL injection defence"

1. **Thu 10 Dec:** Aly sends you a draft matrix made straight from our security rules. **Check every cell yourself** against `supabase/migrations/0003_rls_policies.sql` and `0004_clinic_sessions.sql`. Ask Aly about any cell you don't understand, because you must be able to explain it.
2. **Permission matrix:** the roles (receptionist, doctor, nurse, manager, admin, and "not signed in") × the tables × the actions (read, add, change, delete). Add conditions where they apply, e.g. "own patients only" or "today only". The role names must be **exactly** the ones in your Phase 1 role table.
3. **Half a page on how a login becomes a role:**
    - each login is linked to one staff row by email;
    - the database looks up the role on every request;
    - a deactivated staff member gets nothing;
    - public sign-ups are off.
4. **SQL injection defence, about half a page:**
    - the app never builds SQL from text the user types; it only uses Supabase client methods and database functions with parameters;
    - our database functions contain no dynamic SQL;
    - give 2 real examples from the app, such as patient search and booking.
5. **Send to Marwan by Sat 12 Dec, 22:00.**

### Marwan (documentation lead): sections "Schema and constraints" and "Queries", plus the report

1. **Sat 12 Dec, 18:00 (checkpoint):** send Aly the empty report: cover page, headings for every section, and the figure numbering. If it hasn't arrived by 18:00, Aly starts the report.
2. **Schema and constraints:** a table of every CHECK, UNIQUE and FOREIGN KEY, and the rule it enforces. Also explain that our migration files rebuild the whole database from nothing, in order.
3. **Queries:** Aly sends you `queries.sql` on Thu 10 Dec. Run each query in the Supabase SQL Editor, screenshot the result, and write 2 lines on what it does and which screen uses it. Cover joins, subqueries and views.
4. **Assemble the report**, in this section order:
    1. Introduction
    2. Normalisation
    3. Schema and constraints
    4. Indexes
    5. Queries
    6. Roles and permission matrix
    7. SQL injection defence
    8. The app
    9. Test log
    10. AI-use appendix

   Number and caption every figure.

5. **AI-use appendix:** collect a note from everyone (what you used AI for, or "No AI used").
6. **Send the full PDF to Aly by Sun 13 Dec, 22:00.**

### Judy: "Test log" and proofreading

> Your name goes on the cover only once the TA confirms in writing that you're registered with us. Aly is chasing this. Until then you can still do this work; it just can't be credited to you.

1. **Thu 10 Dec:** install the app. Aly sends you a ready-made app file (`RowGuard.apk`) and the test logins **privately**. No Flutter needed. **Read `judy-guide.pdf` first: it walks you through every step.**
2. **Run every test below.** For each one, write down what you expected, what happened, and Pass/Fail, and take a screenshot. A refused action counts as a **Pass** when the app or the database refuses it. The tutors call this "show me a refusal", and it is the evidence they look for.

   | ID | Sign in as | Do this | Expected |
   |---|---|---|---|
   | TC01 | reception1 | Book an appointment: clinic → doctor → day → time | Booked; shows in Today's list |
   | TC02 | reception1 | Open Book again, same doctor and day | The time you just booked is no longer offered |
   | TC03 | reception1 | Look for vital signs or a diagnosis anywhere | No screen shows them |
   | TC04 | nurse1 | Tap a patient, save readings 120/80, heart rate 72 | Saved; shows under "Already recorded" |
   | TC05 | nurse1 | Enter blood pressure 80/120 (lower number on top) | Refused with a message |
   | TC06 | doctor1 | Open the same patient | Sees the nurse's readings; can save a diagnosis |
   | TC07 | doctor2 | Look at Today's list | Does NOT see doctor1's patients |
   | TC08 | nurse2 | Sign in | "Your login has no access" (account deactivated) |
   | TC09 | any | Sign in with a wrong password | "Wrong email or password." |
   | TC10 | manager1 | Look at the dashboard | Counts per clinic, no patient names |
   | TC11 | admin1 | Look at the dashboard | Staff counts, no patient data |

3. **Quick accessibility check:**
    - set the phone's text size to the largest: does anything get cut off?
    - turn on TalkBack: are the buttons read out?
    - is every colour also shown as text, like the clinic name?

   Write down what you find.

4. **Send the test log to Marwan by Sat 12 Dec, 22:00.**
5. **Proofread the full report, Mon 14 Dec, by 18:00:**
    - role and table names spelled the same everywhere;
    - every screenshot has a caption;
    - the cover page names who wrote each section;
    - no passwords or keys visible in any screenshot.

   Send your list to Aly.

---

## 5. Timeline

| Day | What happens |
|---|---|
| **Thu 10 Dec** | Aly runs the index evidence and sends drafts to Badrawy and Marwan. Eissa and Judy get the app running |
| **Fri 11 Dec** | Last 2 screens done. Eissa takes screenshots; Judy runs the tests |
| **Sat 12 Dec, 18:00** | Marwan's empty report to Aly (checkpoint) |
| **Sat 12 Dec, 22:00** | **Every section to Marwan** |
| **Sun 13 Dec, 22:00** | **Full report PDF to Aly** |
| **Mon 14 Dec** | Aly checks it; Judy proofreads (by 18:00); fixes back to Marwan by 20:00 |
| **Tue 15 Dec, 20:00** | **Aly uploads** the PDF, `.sql` and zip |
| Wed 16 Dec, 23:59 | Moodle deadline (our spare day) |

## 6. Rules for everyone

1. **Never** share or screenshot the Supabase `service_role` (secret) key. The app settings file and the test passwords come from Aly privately. Never post them in the group chat or on GitHub.
2. **Fake data only.** Every patient in our app is made up. Keep it that way.
3. **Check your screenshots:** no keys, no passwords, and no real names or emails in them.
4. **Write in your own words.** If you used AI, tell Marwan what you used it for, for the AI-use appendix.
5. **Stuck for more than 30 minutes?** Message Aly. Don't wait until the deadline.
6. **File names:** `Phase2_<section>_<YourName>.docx`, e.g. `Phase2_TestLog_Judy.docx`.
