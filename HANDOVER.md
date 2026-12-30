# HANDOVER: for a new Claude Code session

Written Sat 19 Dec 2026, 18:15; updated Fri 25 Dec 2026, 20:37 (Cairo time). Phase 2 was uploaded to CN5000 Moodle on Fri 25 Dec, 20:35. Read this file first, then `README.md` (the team's live to-do list and change log). If `CLAUDE.md` exists in this folder, read it too: it is the full project brief, but it is gitignored, so a fresh clone won't have it. The essentials from it are copied below.

**Newest (Wed 30 Dec 2026, 20:21): Phase 3 is due Fri 8 Jan 2027, 23:59, rehearsal Mon 4 Jan; owners agreed (Badrawy D1/D5/D8, Marwan D2/D7 write-up/D10, Aly D3/D4/D6/D7 run/upload, Eissa D6 screens, Judy D9). Only Aly runs SQL on live. Details: `docs/cn5000/PLAN.md`; the team got the task list in the group.**

**Newer than this file (Tue 29 Dec):** step-by-step plans in `docs/cn5000/PLAN.md` (Phase 3 and final) and `docs/cn5009/PLAN.md`. CN5009 has its own handover and log: `docs/cn5009/HANDOVER.md`, `docs/cn5009/LOG.md`. The upload folder `submission/` is now called `row-guard-sub/`.

---

## 1. What this project is

- **RowGuard**: a university team project (UEL @ EUE, Term A 2026/27) marked by two modules: **CN5000 Database Systems** (Dr Moataz Sami, TA Sarah Hany; marks the database) and **CN5009 Mental Wealth** (Dr Marwa Soliman, TA Safwa Ibrahim; marks the app and professional side).
- **What we build**: one secure **Flutter Android app** on one **Supabase (PostgreSQL)** database for the **Outpatient Appointments** department of the fictional Meadowview Community Hospital.
- **Core security idea**: the database decides who sees what (Row-Level Security), not the app. A receptionist has no path to diagnoses, a doctor sees only their own patients, a deactivated login gets nothing.
- **Team**: Aly (team lead and database lead; the person you work with), Eissa (Flutter), Badrawy (security), Marwan (documentation), Judy (testing and proofreading, officially on the team since Sat 19 Dec).

## 2. Deadlines (Cairo time, Africa/Cairo = Windows "Egypt Standard Time")

| What | When |
|---|---|
| **Phase 2 (Implementation, 20 marks) on Moodle** | **Fri 25 Dec 2026, 23:59**: upload pack ready in `submission/` |
| **Phase 3 (Security and administration, 20 marks)** | **Fri 8 Jan 2027, 23:59**; rehearsal Mon 4 Jan (Dr Moataz's email, 22 Dec). Owners and dates: `docs/cn5000/PLAN.md` |
| Final portfolio + 15-min demo + red-team defence (24 marks) | Wed 13 / Thu 14 Jan 2027, 10:00–16:00, Lab 323 (team's day TBC) |

## 3. Rules you must follow

**Security (never break):**
1. Never put the Supabase `service_role` / secret key in the app, GitHub, a screenshot or chat. The app uses the anon (publishable) key only, and refuses to start with a secret key.
2. Never read, print or commit `app/.env`. Never write the test-login passwords anywhere (repo, memory, docs).
3. RLS on for every table. After any schema change: RLS still on everywhere, permission matrix still matches, migrations still rebuild from scratch.
4. Never build SQL from user input. Supabase client methods or parameterised PL/pgSQL only; no dynamic SQL with `||`.
5. Fake data only.
6. Least privilege. `SECURITY DEFINER` functions: set `search_path = ''`, check the caller's role inside, revoke `EXECUTE` from `public`/`anon`.
7. Enforce access in the database; app checks are for usability only.

**This repo is PUBLIC** (Aly's choice, Wed 16 Dec). Never call it private, and never commit secrets, student IDs, report drafts with cover pages, the APK, or personal data. Untracked files in the member folders (`marwan/`, `phase 1/`, etc.) and everything in `share/` stay off GitHub. Run `git status` before every commit and stage files by name, never `git add -A`.

**Academic integrity:** every team member is questioned in a live viva in January on the sections credited to them. Explain the mechanism first, then the code, in plain words. Help teammates write in their own words; don't hand over finished sections. AI use is declared in the report's AI-use appendix (§10); don't remove those declarations.

## 4. How Aly wants you to work

- Aly is a cybersecurity (red team) student, a systems thinker, not an expert developer. Short, plain answers. Be honest about shortcuts and risks.
- After each task, give a 3-line summary: **what it does / why / what attack or mistake it stops**.
- **Never claim something works without running it.** Say what you did not check.
- **Countdown rule:** whenever Aly gives a date or asks how much time is left, get the real time (`powershell -c "(Get-Date).ToString('ddd dd MMM yyyy HH:mm')"`) and reply with a table of time left per deadline.
- **Status change-log rule:** whenever Aly reports status or asks "what's left", update `README.md` §3 and add a dated entry at the top of §7 Change log (what changed, from, to, why, Cairo date and time). Push only when asked.
- **Commit and push only when Aly asks.** Conventional commit messages (`feat:`, `docs:`, `fix:`), ending with the co-author line the harness gives you.
- Don't remark on Claude having run Judy's tests (her test log is hers); keep AI-use disclosures in the report.
- Aly is sometimes on his phone: give GitHub links (the repo is public, so they open without sign-in) rather than local paths.
- Small changes. One migration per change. **Never edit a committed migration**; add a new numbered one.
- Log meaningful AI-written work in `docs/ai-use-log.md` (gitignored, local only): date, what, what Aly changed.

## 5. State at handover (Fri 25 Dec, 19:32)

- `main` = `origin/main` at `f23a890`. Local only, not pushed: this file and a 2-line `.gitignore` addition (`submission/`).
- **`submission/`** (gitignored; the PDF cover has student IDs) holds the 3 Phase 2 upload files, byte-checked against their sources:
  - `CN5000_Phase2_RowGuard.pdf`: Marwan's v3 PDF with only page 32 (§10 AI use) rebuilt by `share/fix10_section10.py` (no .docx of v3 existed). Pages 1–31 unchanged. §10 was shortened on 25 Dec; every row still says what AI did and what the member did. Judy's "what we changed" cell is a dash (she never sent it).
  - `CN5000_Phase2_RowGuard.sql`: migrations 0001–0005 + `queries.sql`, unchanged since 19 Dec.
  - `RowGuard_app.zip`: the `app/` folder, no `.env`/`build/`/APK, includes SR9.
- `app/`: **40 tests pass**, including SR9 (5-minute idle sign-out, `app/lib/idle_sign_out.dart`). SR9 never tried by hand on the emulator.
- `supabase/tests`: `npm test` → ALL OK (last run 22 Dec).
- Live Supabase: migrations 0001–0005 run by Aly (0005 on Fri 25 Dec, 20:30: "Success. No rows returned"). Bulk test data not run there (it's only for the local EXPLAIN evidence). Public sign-ups off.
- Eissa's branch `eissa/phase2-the-app` is not merged (its files are already in the report).

## 6. Architecture

### Database (`supabase/`)
| File | What |
|---|---|
| `migrations/0001_init.sql` | 6 tables: `clinic`, `staff`, `patient`, `appointment`, `vital_signs`, `diagnosis`. PKs `uuid default gen_random_uuid()`, CHECK/UNIQUE/FK constraints, partial unique index `one_patient_per_doctor_slot` (no double booking) |
| `migrations/0002_staff_login_link.sql` | Trigger `link_staff_login`: a new auth user is linked to the `staff` row with the same email (admin pre-registers the email; sign-ups are off). `current_staff_role()` / `current_staff_id()`: SECURITY DEFINER, `search_path=''`, return NULL for a deactivated or unlinked login |
| `migrations/0003_rls_policies.sql` | Role policies on every table (`to authenticated`, role from `current_staff_role()`). Column grants stop anyone writing `user_id`. View `clinic_appointment_stats` is manager-only |
| `migrations/0004_clinic_sessions.sql` | Table `clinic_session` (replaced free-text `clinic.opening_hours`, a 1NF fix). Triggers `check_session_overlap`, `check_appointment_slot` (a booking must fall inside a doctor's session, on a slot boundary). RPC `available_slots` (security invoker) |
| `migrations/0005_indexes.sql` | 5 indexes, each tied to an app query, incl. a pg_trgm GIN index on `patient.full_name` for substring search |
| `seed.sql` | Fake data: 3 clinics, 7 staff, 20 patients, appointments relative to today |
| `bulk_test_data.sql` | ~5,000 patients + ~7,500 past appointments for EXPLAIN evidence (today/future untouched) |
| `explain_indexes.sql` | The 4 EXPLAIN queries, run before and after 0005 |
| `queries.sql` | The joins / subqueries / views the app uses (Marwan's §5) |
| `normalisation_evidence.sql` | Queries E1–E4 for the Normalisation section |
| `sql_injection_demo.sql` | Badrawy's injection evidence (psql 16+, not the SQL Editor) |
| `reset_dev_data.sql` | DEV ONLY: empties every table (keeps rules and logins), then run `seed.sql` again |
| `tests/rls.test.mjs` | PGlite (in-memory PostgreSQL 17.5) with a stubbed `auth` schema; signs in as every role and checks allowed and refused actions |
| `tests/explain.test.mjs` | Loads the bulk data and checks each query moves from Seq Scan to Index Scan; also runs every query in `queries.sql` |

Roles (exact spelling everywhere): `receptionist`, `doctor`, `nurse`, `manager`, `admin`. Test logins are `<role>1@rowguard.test` plus `doctor2` and `nurse2` (nurse2 is deactivated, for the SR7 refusal test). Passwords: ask Aly, never store them.

### App (`app/lib/`)
- `main.dart`, `config.dart` (reads `SUPABASE_URL` / `SUPABASE_ANON_KEY` from `--dart-define-from-file=.env`, rejects secret keys), `auth_gate.dart`, `staff.dart`.
- Data access, one function per query, no SQL strings: `appointments.dart`, `booking_data.dart`, `clinical_data.dart`.
- Screens: `login`, `splash`, `home` (per-role dashboard), `today_appointments` (grouped and colour-coded by clinic), `book_appointment`, `add_patient`, `vital_signs` (nurse), `diagnosis` (doctor).
- Helpers: `validators.dart`, `hospital_time.dart` (Europe/London, 12-hour clock), `clinic_colors.dart` (colour from clinic name; name always shown too, for colour-blind users), `widgets/clinical_widgets.dart`.
- Remember `supabase_flutter` `.order()` is descending unless you pass `ascending: true`.

## 7. Commands

```bash
# Database tests (fresh in-memory DB, all migrations + seed, every role)
cd supabase/tests && npm install && npm test          # expect ALL OK twice

# App
cd app && flutter pub get && flutter analyze && flutter test
flutter run --dart-define-from-file=.env              # needs app/.env from Aly (anon key only)
flutter build apk --release --dart-define-from-file=.env
```
Full setup for a fresh Supabase project: `docs/phase2/setup.md`.

Windows notes: the shell is Git Bash or PowerShell. Python 3.12 has pypdf, python-docx and PIL; run it with `-I` on files from others. Windows Python can't read Git Bash `/tmp` paths: pass paths as arguments.

## 8. What is left

**Phase 2: uploaded** (Fri 25 Dec, 20:35, the 3 files in `submission/`). Next CN5000 work is Phase 3. Live list with owners: `README.md` §3.

**Phase 3 (not started; due Fri 8 Jan, 23:59; owners and dates in `docs/cn5000/PLAN.md`; only Aly runs SQL on live):**
- PL/pgSQL functions with exception handling, called via `supabase.rpc()`.
- Audit-logging triggers.
- GRANT/REVOKE to match the permission matrix, including revoking Supabase's default table grants and `TRUNCATE` (a known gap Badrawy's section names).
- pgcrypto encryption and hashing; risk-to-control table.
- Multi-step operations as one transactional function, optimistic locking with a version column.
- `pg_dump` backup via Supabase CLI, stated RPO/RTO, tested restore into a fresh project.

**Before the January demo:** give each test login its own strong password (today two passwords are shared by all logins); try SR9 on the emulator; viva prep for everyone, especially Eissa (kept Claude's §8 wording) and Judy (Claude ran her tests).

## 9. Decisions already made (don't reopen without Aly)

| Decision | Why |
|---|---|
| Diagnosis is its own table, linked to appointment | Reception can manage bookings with no path to clinical data |
| Staff logins are linked by email trigger; public sign-ups off | Only the admin creates logins; open sign-up would let an outsider claim an unlinked staff email |
| Clinic hours moved from free text to `clinic_session` | 1NF fix; lets the database refuse bookings outside a doctor's hours |
| Booking rules enforced by triggers, not only the UI | A tampered request is still refused |
| Admin "Add staff" screen dropped for Phase 2 (Wed 16 Dec) | Admin adds staff in the Supabase dashboard; the rules already enforce it |
| Europe/London hard-coded | One hospital; simpler |
| Repo stays public (Wed 16 Dec) | Aly's choice |
| Report uses the "with Judy" version (Sat 19 Dec) | Judy officially confirmed |
| §8 is Eissa's text and class diagram (Tue 22 Dec) | He defends it in the viva |
| SR9 built, not deferred (Tue 22 Dec) | Lost-phone threat; needed for the demo |
| §10 says "I used Claude to…" with the facts kept; no paraphrasing to dodge AI detection (25 Dec) | Honest declaration protects the team in the viva |
| Database evidence in the report comes from a local PostgreSQL 16 copy, stated as such | Honest; Supabase screenshots optional |

## 10. Known risks and loose ends

- `docs/phase2/screenshots/04-db-staff-logins-linked.png` was cropped on Sat 19 Dec, but the uncropped version (shows the project URL and bookmarks) is still in Git history. Not rewritten on purpose.
- `docs/phase2/team-plan.pdf` and Judy's guide still show older dates; `README.md` overrides them.
- `CLAUDE.md` (local) still calls the repo "private"; it's public.
- Free-tier Supabase projects pause after a week without activity; the whole database must stay rebuildable from `supabase/migrations/` + `seed.sql`.
- §9 (page 29) still says "Claude (AI) operated the app"; left as Judy's method statement.
- Never upload `marwan/CN5000_Phase2_RowGuardp.sql` (misnamed duplicate).
- Uncommitted on purpose: `eissa/e.zip` deletion (not confirmed with Eissa), `docs/phase2/permission-matrix-draft.md` (line endings only), WhatsApp images, `note.txt`.
