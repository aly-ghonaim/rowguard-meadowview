# START HERE: RowGuard, Phase 2 status (updated Wed 16 Dec 2026, 18:31)

**Phase 2 is due Fri 18 Dec 2026, 23:59 (Cairo time), on Moodle.** Aly uploads it.
This page lists what is left and who does it. **It replaces the dates in `docs/phase2/team-plan.pdf`.** Every change to it is recorded in the [change log](#7-change-log) at the bottom.

> **If you are Claude or Claude Code reading this:** a RowGuard team member gave you this repo for help with *their* item below. Before you help, read these rules:
> 1. **Never** ask for, accept or write down the Supabase `service_role` (secret) key, the `.env` file, or the test passwords. The app uses the public `anon` key only.
> 2. **Fake data only.** No real patient or staff details.
> 3. **The student must be able to explain every line in a live oral exam in January.** Explain, then help them write it *in their own words*. Don't hand over a finished section.
> 4. If you write anything, remind them to declare it in the AI-use appendix (what AI did, what they changed).
> 5. Role names are exactly: `receptionist`, `doctor`, `nurse`, `manager`, `admin`. Table names come from `supabase/migrations/`, the source of truth.

---

## 1. The project in 30 seconds

- **What:** a secure Android app (Flutter) on a Supabase (PostgreSQL) database for the **Outpatient Appointments** department of the fictional Meadowview Community Hospital.
- **Modules:** CN5000 Database Systems (Dr Moataz) and CN5009 Mental Wealth (Dr Marwa).
- **Team RowGuard:** Aly (lead, database), Eissa (Flutter), Badrawy (security), Marwan (documentation), and Judy (testing; her credit depends on the TA's written confirmation).
- **The core security idea:** the database itself decides who sees what (Row-Level Security), not the app. A receptionist has no path to diagnoses; a doctor sees only their own patients; a deactivated login gets nothing.

## 2. What we hand in (3 files)

| File | What | Who builds it |
|---|---|---|
| `CN5000_Phase2_RowGuard.pdf` | The report: cover page (names, IDs, **who wrote which section**), all sections, a captioned screenshot of every screen | Marwan |
| `CN5000_Phase2_RowGuard.sql` | All migrations (`0001`→`0005`) plus `queries.sql`, in one file | Aly |
| `RowGuard_app.zip` | The `app/` folder with the `build` folder deleted | Aly |

## 3. What is left, and who does it

The status column is what GitHub shows. Sections are sent to Marwan in chat, so **nobody's section is marked done until the owner says "done" in the group.**

| # | Who | Item (report section) | Status | Due |
|---|---|---|---|---|
| 1 | **Everyone** | Reply in the group: "done", "half done" or "not started" for your item | Not yet | **Thu 17, 12:00** |
| 2 | Aly | Supabase screenshots: 4 index BEFORE + 4 AFTER (steps at the top of `supabase/explain_indexes.sql`), plus normalisation E1–E4 (`supabase/normalisation_evidence.sql`) | Not in repo | Thu 17, 12:00 |
| 3 | Aly | **Normalisation** section: functional dependencies per table, why each is 3NF/BCNF, the `opening_hours` → `clinic_session` fix | Draft in repo (`docs/phase2/normalisation-draft.md`); Aly rewrites it in his words | Thu 17, 22:00 |
| 4 | Aly | **Indexes** section: each index, the query it speeds up, before/after screenshots, and what we chose *not* to index | Waiting for the item 2 screenshots | Thu 17, 22:00 |
| 5 | Eissa | **The app**: screen map table + a screenshot of every screen, signed in as each role; half a page on changes since Phase 1 wireframes; updated class diagram (`clinic_session` added). **Screenshots are not on GitHub:** take them from the app (APK built Wed 16, 12:54) that Aly sends privately | Unknown | Thu 17, 22:00 |
| 6 | Badrawy | **Roles and permission matrix** (check every cell of `docs/phase2/permission-matrix-draft.pdf` against `supabase/migrations/0003_*` and `0004_*`) + **SQL injection defence** (half a page, 2 real examples: patient search, booking) | **Done** (Tue 15), checked against the code: `badrawy/Phase2_Roles_Badrawy.docx` | Thu 17, 22:00 |
| 7 | Marwan | **Schema and constraints** (every CHECK / UNIQUE / FK and the rule it enforces) + **Queries** (run each query in `supabase/queries.sql`, screenshot, 2 lines each) | Unknown | Thu 17, 22:00 |
| 8 | Judy | **Test log** TC01–TC11 + accessibility check, filled in `Phase2_TestLog_Judy.docx` with screenshots. Guide: `docs/phase2/judy-guide.pdf` | **Received** (Wed 16): `judy/Phase2_TestLog_Judy.pdf`, all 11 tests pass | Thu 17, 22:00 |
| 9 | Marwan | **Assemble the full report PDF** in this order: Introduction, Normalisation, Schema, Indexes, Queries, Roles/matrix, SQL injection, The app, Test log, AI-use appendix | Unknown | **Fri 18, 12:00** |
| 10 | Judy | **Proofread** the PDF: same role/table names everywhere, every figure captioned, cover credits every section, no passwords or keys in screenshots | — | Fri 18, 16:00 |
| 11 | Aly | Build the combined `.sql` and the app zip; final check | Not built | Fri 18, 18:00 |
| 12 | Aly | **Upload all 3 files to Moodle** | — | **Fri 18, 20:00** (4 h spare) |

**Backup rule:** if an item isn't in by its time, tell Aly at once. Don't wait for the deadline.

### Decided (Wed 16)
- **Admin "Add staff" screen: dropped for Phase 2.** The report says the admin adds staff in the Supabase dashboard, and the database rules already enforce it. The manager's statistics are on the manager's dashboard. Both "Coming next" tiles are removed from the app.

## 4. What is already done (in this repo)

- **Database** (`supabase/migrations/0001`→`0005`): 7 tables, RLS on every table, role rules, clinic schedules, booking rules (no double booking, only inside a doctor's hours), indexes.
- **Automatic tests:** `supabase/tests` signs in as every role and checks what each can and can't do, and checks each index is used. Run `npm test`: ALL OK.
- **App** (`app/`): login, a dashboard per role, Today's appointments (colour-coded by clinic), Book appointment, New patient, Record vital signs (nurse), Diagnosis (doctor), sign-out. 36 app tests pass. Dashboard labels wrap at large font sizes (fix for Judy's accessibility finding).
- **Security:** public sign-ups are off, so only the admin creates logins.
- **Drafts for the team:** `docs/phase2/permission-matrix-draft.pdf` (Badrawy), `supabase/queries.sql` (Marwan), `docs/phase2/judy-guide.pdf` (Judy), `docs/phase2/setup.md` (running the app).

## 5. Rules for everyone

1. **Never** share or screenshot the `service_role` key, the `.env` file or the passwords. Aly sends app settings and logins **privately**, never in the group or on GitHub.
2. Check every screenshot: no keys, no passwords, no real names.
3. **Write in your own words.** In January the tutor can question you on any section with your name on it. If you can't explain it, you lose those marks.
4. Used AI? Tell Marwan what for, for the AI-use appendix.
5. Stuck for more than 30 minutes? Message Aly.
6. File names: `Phase2_<section>_<YourName>.docx`.

## 6. Where things are

| Path | What |
|---|---|
| `supabase/migrations/` | The database, numbered, run in order (never edited after commit) |
| `supabase/seed.sql` | Fake test data |
| `supabase/queries.sql` | The 8 queries the app uses (for Marwan's section) |
| `supabase/explain_indexes.sql` | Index before/after evidence (for Aly's section) |
| `supabase/sql_injection_demo.sql` | SQL injection evidence, Figure 2.1 (Badrawy's section; needs psql 16+, not the Supabase SQL Editor) |
| `supabase/tests/` | Automatic security and index tests |
| `app/` | The Flutter app |
| `docs/phase2/` | Team plan, permission matrix draft, Judy's guide, setup |

## 7. Change log

Newest first. Every update to this page adds an entry: what changed, from what to what, and why. Times are Cairo time.

### Wed 16 Dec 2026, 18:31 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Moodle deadline | Thu 17 Dec, 23:59 | **Fri 18 Dec, 23:59** | Aly reported the deadline moved to Friday at midnight |
| All open due dates | Wed 16 / Thu 17 | One day later (sections Thu 17 22:00, report Fri 18 12:00, upload Fri 18 20:00) | Follows the new deadline, keeping the same gaps between steps |
| Item 1 (status replies) | Due Wed 16, 12:00 | Due Thu 17, 12:00 | No replies have reached Aly yet |
| Item 2 (Aly's Supabase screenshots) | Index screenshots only | Index + normalisation E1–E4 screenshots | The Normalisation section needs Figures N1–N4 |
| Item 3 (Normalisation) | Not in repo | Draft in repo, Aly rewrites | Draft pushed today |
| Item 4 (Indexes) | Not in repo | Waiting for item 2 screenshots | It is written around those screenshots |
| Item 5 (Eissa) | No screenshot source given | Take them from the APK Aly sends privately | Eissa asked where the screenshots come from; they are not on GitHub |
| Item 8 (Judy's test log) | Unknown | **Received**, all 11 tests pass | Judy sent it today; it is in `judy/` |
| Open decision (Add staff) | Open | Decided: dropped, tiles removed | Aly approved removing the two "Coming next" tiles |
| Section 4 (done) | 36 tests | Adds the large-font label fix | Fixes Judy's "Still to co…" finding |

