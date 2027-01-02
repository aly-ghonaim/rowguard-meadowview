# START HERE: RowGuard, project status (updated Wed 30 Dec 2026, 20:17)

**Phase 2 was uploaded to CN5000 Moodle on Fri 25 Dec 2026, 20:35.**
**Next confirmed date: final submission, demo and defence, Wed 13 / Thu 14 Jan 2027, 10:00–16:00, Lab 323** (our day not confirmed). **Phase 3 (20 marks) is due Fri 8 Jan 2027, 23:59, with a rehearsal on Mon 4 Jan** (Dr Moataz's email of 22 Dec).
This page lists what is left and who does it. **It replaces the dates in `docs/phase2/team-plan.pdf`.** Every change to it is recorded in the [change log](#7-change-log) at the bottom.

> **New Claude Code session taking over the project for Aly?** Read [`HANDOVER.md`](HANDOVER.md) first.
>
> **If you are Claude or Claude Code reading this:** a RowGuard team member gave you this repo for help with *their* item below. Before you help, read these rules:
> 1. **Never** ask for, accept or write down the Supabase `service_role` (secret) key, the `.env` file, or the test passwords. The app uses the public `anon` key only.
> 2. **Fake data only.** No real patient or staff details.
> 3. **The student must be able to explain every line in a live oral exam in January.** Explain, then help them write it *in their own words*. Don't hand over a finished section.
> 4. If you write anything, remind them to declare it in the AI-use appendix (what AI did, what they changed).
> 5. Role names are exactly: `receptionist`, `doctor`, `nurse`, `manager`, `admin`. Table names come from `supabase/migrations/`, the source of truth.

---

## 1. The project in 30 seconds

- **What:** a secure Android app (Flutter) on a Supabase (PostgreSQL) database for the **Outpatient Appointments** department of the fictional Meadowview Community Hospital.
- **Modules:** CN5000 Database Systems (Dr Moataz Sami) and CN5009 Mental Wealth (Dr Marwa Soliman).
- **Team RowGuard:** Aly (lead, database), Eissa (Flutter), Badrawy (security), Marwan (documentation), and Judy (testing and proofreading; officially on the team since Sat 19 Dec).
- **The core security idea:** the database itself decides who sees what (Row-Level Security), not the app. A receptionist has no path to diagnoses; a doctor sees only their own patients; a deactivated login gets nothing.

## 2. What we hand in (3 files)

| File | What | Who builds it |
|---|---|---|
| `CN5000_Phase2_RowGuard.pdf` | The report: cover page (names, IDs, **who wrote which section**), all sections, a captioned screenshot of every screen | Marwan |
| `CN5000_Phase2_RowGuard.sql` | All migrations (`0001`→`0005`) plus `queries.sql`, in one file | Aly |
| `RowGuard_app.zip` | The `app/` folder with the `build` folder deleted | Aly |

## 3. What is left, and who does it

### Now (Mon 28 Dec): Phase 3 and the final
Phase 3 owners agreed Wed 30 Dec; the rest are proposed. Only Aly runs SQL on the live project. **Exact steps and dates:** [CN5000 plan](docs/cn5000/PLAN.md) · [CN5009 plan](docs/cn5009/PLAN.md) · [CN5009 log](docs/cn5009/LOG.md).

| # | What | Owner (proposed) | Status |
|---|---|---|---|
| N1 | Find out our final day (13 or 14 Jan) and what CN5009 wants handed in (questions to Safwa Ibrahim). Phase 3 date: found, Fri 8 Jan | Aly | Open |
| N2 | Phase 3 database: GRANT/REVOKE and pgcrypto (Badrawy, SQL to Aly Fri 1 / Sun 3 Jan); audit triggers (Marwan, Fri 1 Jan); PL/pgSQL functions, version column, transactional booking (Aly, Sat 2 – Sun 3 Jan) | Badrawy, Marwan, Aly | Badrawy's 0006, 0010 and 0011 merged, Aly's 0008 (version column, safe status change) written on his laptop; all tests pass, none run on live. 0007 and 0009 not started. Before 0010: app reads notes via `get_diagnoses`, Vault key created |
| N3 | Phase 3 backup: Aly runs `pg_dump` and the restore (Tue 5 Jan); Marwan writes RPO/RTO and how the backup is protected (Wed 6 Jan) | Aly, Marwan | Not started |
| N4 | Phase 3 app: Aly calls the new functions with `rpc()`; Eissa shows a refused action per role (Tue 5 Jan, app freeze) | Aly, Eissa | Aly: the doctor's diagnosis screen now reads notes through `get_diagnoses` (on `main`; works only once 0010 is on live), and the status change calls `set_appointment_status` (needs 0008 on live first). Rest not started |
| N5 | Risk-to-control table; updated permission matrix (Tue 5 Jan) | Badrawy | Written in his Word file, not in the repo yet; rows 7, 13, 14 wait for the audit log and the restore test |
| N6 | Test every role again after Phase 3 (Thu 7 Jan) | Judy | Waiting for N2, N4 |
| N11 | Phase 3 report: Marwan assembles each owner's section (Thu 7 Jan, 22:00); Aly checks and uploads (Fri 8 Jan, by 20:00) | Marwan, Aly | Not started |
| N7 | Final portfolio (3,000–4,000 words), privacy and GDPR section, earlier sections revised from feedback | Marwan, everyone for their own section | Not started |
| N8 | One-page individual reflection | Everyone | Not started |
| N9 | CN5009 side (40 marks, own plan): problem statement, risk register with business impact, written policies and procedures, usability and accessibility tests, user guide, executive summary. Risk register moved to Thu 7 Jan and policies/procedures to Fri 8 Jan, after Phase 3 | Judy, Badrawy, Eissa, Marwan | Badrawy's risk register and 5 policies are written (his report says so; files not in the repo). The rest: not started |
| N10 | Before the demo: a strong separate password per test login; try SR9 on the emulator; viva prep and a 15-minute rehearsal | Aly, everyone | Open |

### Phase 2 record (uploaded Fri 25 Dec)
The rest of section 3 is kept as it stood at upload.

Marwan's full report draft is in (`marwan/CN5000_Phase2_RowGuard.docx`, 32 pages). It still has **highlighted notes** addressed to people by name. Each person below answers their notes, then Marwan removes them. The status column is what Aly knows; **nothing is done until the owner says "done" in the group.**

### Progress at a glance (Fri 25 Dec, 18:28)
| Person | Done | Still to do |
|---|---|---|
| Aly | 7 of 9 | A2, A3: §2 and §4 went in as drafted (declared in §10); be ready to explain them in the viva |
| Eissa | 3 of 3 | Nothing for Phase 2 (in the v3 report) |
| Marwan | 6 of 6 | Nothing (final PDF made from his v3) |
| Badrawy | 1 of 2 | B2 (viva prep for January) |
| Judy | 1 of 3 | J2 (proofread: can start on v3 now), J3 (her "what I checked" cell in §10) |
| **Team** | **18 of 23 items (78%)** | By effort, Phase 2 is about **95%** done: the database, app and report draft are finished; what is left is checking, wording and packaging |

**Whole project (80 marks):** Phase 1 (16) done · Phase 2 (20) about 95% · Phase 3 (20) not started · Final (24) about 5% (SR9 built). About **36 of 80, roughly 45%**. Percentages by effort are estimates, not measurements.

**Waiting on Aly and Judy:** the final PDF (M6) needs only Aly's §10 row (A6) and Judy's "what I checked" cell (J3). Aly also decides A2/A3 (§2 and §4 wording).

### Aly
| # | What | Status |
|---|---|---|
| A1 | Find out whether the Phase 2 deadline was extended, and tell the group | **Done** (Sat 19): extended to Fri 25 Dec |
| A2 | **§2 Normalisation:** rewrite it in your own words (it was built from Claude's draft) and confirm your credit on the cover | Open (every fact in §2 checked against the database on Tue 22: all correct; only the wording is left) |
| A3 | **§4 Indexes and §1.4:** confirm or rewrite the text. Either swap in your own Supabase screenshots or tell Marwan to delete the notes | Open (every fact in §4 checked on Tue 22: all correct; keep the local PostgreSQL figures, as decided) |
| A4 | **SR9 (automatic sign-out after 5 minutes):** it is not in the app. Tell Marwan: "future work" for Phase 2, or build it before the January demo | **Done** (Tue 22): built, 4 new tests, new APK. Tell Marwan SR9 is implemented. Still to do: try it once on the emulator |
| A5 | Check your surname on the cover ("Ghoneim") | **Done** (Tue 22): it must be **Ghonaim**. Tell Marwan |
| A6 | Fill your row of the §10 AI-use appendix | **Done** (Fri 25): in the final PDF, from the Tue 22 draft |
| A7 | Chase the TA for written confirmation that Judy is on the team (decides which report version is uploaded) | **Done** (Sat 19): Judy is officially on the team |
| A8 | Build `RowGuard_app.zip` (`app/` without `build/`) | **Done** (Tue 22): in `share/`, includes SR9, checked: no `.env`, no `build/`, no keys |
| A9 | Final check of all 3 files, then upload | Files checked Fri 25 18:28 (`share/CN5000_Phase2_RowGuard.pdf`, `marwan/CN5000_Phase2_RowGuard.sql`, `share/RowGuard_app.zip`). **Done**: uploaded to CN5000 Moodle Fri 25 Dec, 20:35, from `submission/` |

### Eissa
| # | What | Status |
|---|---|---|
| E1 | **§8 The app:** ~~check Marwan's version~~ **Changed Tue 22: §8 uses Eissa's text and class diagram** (branch `eissa/phase2-the-app`, facts checked against the code: correct). It was drafted with Claude: rewrite anything you would not say yourself, then tell Marwan "my §8 is final" | **Done** (v3, Thu 24): his §8 is in the report. His §10 row says he read it and did not change the wording |
| E2 | From the **new** APK (rebuilt Tue 22 with SR9; Aly sent it to Eissa privately on Tue 22), send Marwan 3 screenshots: doctor Home, nurse Home, New patient. If you can, also re-take manager Home and admin Home (they still show the old "Coming next" tiles) | **Done** (v3): Figures 8.11 to 8.15 from the 22 Dec APK, taken on an emulator on Wed 23 by Claude while Eissa signed in (declared) |
| E3 | Fill your row of the §10 AI-use appendix. Must say Claude drafted §8 and checked it against the code | **Done** (v3) |

### Marwan
| # | What | Status |
|---|---|---|
| M1 | §3 Schema and §5 Queries | **Done** (checked by Claude: every number matches the database) |
| M2 | Combined `CN5000_Phase2_RowGuard.sql` | **Done** (runs with no errors on an empty database) |
| M3 | Add Eissa's screenshots as Figures 8.13 to 8.15 (and replace 8.11, 8.12 if new ones come) | **Done** (v3, Thu 24): 8.11 to 8.15 in |
| M4 | **New (Tue 22): replace the §8 text and Figure 8.1 with Eissa's** (`eissa/phase2/Phase2_TheApp_Eissa.docx`, `Eissa_ClassDiagram_Phase2.png` on his branch). Keep your figures 8.2–8.12 and add the 3 new screenshots. Cover: §8 "Written by" = Eissa. This also fixes two errors in the old §8 (the FR8 sentence said the §6 policies apply in the Supabase dashboard, which skips RLS; §8.2 called the nurse's tap new). Then remove each highlighted note once its owner answers: cover, §1.4, §2, §4, the SR9 sentence in §8, §8.4, the TC10/TC11 sentence in §9 | **Done** (v3, Thu 24): Eissa's §8 and Figure 8.1 in, cover credits §8 to Eissa, notes removed. The §2/§4 text is unchanged: A2/A3 still open |
| M5 | Fill your own §10 row: what you checked and changed, and that you can explain §3 and §5 | **Done** (v2, Tue 22) |
| M6 | Export the final PDF and send it to Aly. **Use the "with Judy" version** (`CN5000_Phase2_RowGuard_with_Judy.docx`): Judy is confirmed. Carry every other fix into that file | **Done** (Fri 25): final PDF made from his v3 by rebuilding only §10 (page 32): Aly's row filled, Eissa's and Judy's rows reworded to "I used Claude to…", Judy's empty cell now a dash. Pages 1–31 unchanged. Also: his `.sql` copy is misnamed `...RowGuardp.sql` (same content); upload `CN5000_Phase2_RowGuard.sql` |

### Badrawy
| # | What | Status |
|---|---|---|
| B1 | §6 Roles and permission matrix, §7 SQL injection | **Done** |
| B2 | Prepare for January: explain every cell of the matrix and both injection examples without notes | Ongoing |
| B3 | Optional: help Eissa get the screenshots done fast | Optional |

### Judy
| # | What | Status |
|---|---|---|
| J1 | Test log and accessibility check | **Done** (in §9) |
| J2 | Proofread the final PDF: same role and table names everywhere, every figure captioned, no passwords or keys in any screenshot | Waiting for M6 |
| J3 | Fill the "what you checked" cell of your §10 row | Open |

**Backup rule:** if you are stuck or late, tell Aly at once.

### Decided (Tue 22)
- **§8 The app uses Eissa's own text and class diagram**, with Marwan's existing figures plus the 3 new screenshots. Eissa is credited for §8. Why: he defends §8 in the January viva, and his text is correct against the code. **Correction (Tue 22, later):** Eissa says his text was drafted with Claude, not fully in his own words. He is rewriting what he would not say himself and will declare it in his §10 row.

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

### Sat 2 Jan 2027, 17:20 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| D3, `0008` (ticket 006) | Not started | Written and tested with the app change: 138 database checks, 41 app tests, 200 two-session races. Not committed, not on live | Due today; stops two receptionists overwriting each other |

### Sat 2 Jan 2027, 17:09 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| N9, Badrawy's part | Not started | Risk register and 5 policies written, not in the repo yet | His CN5009 individual report, Appendix B; he asked what he has left |

### Sat 2 Jan 2027, 16:54 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Rehearsal slides | `RowGuard_Rehearsal.pptx`, 11 slides | `RowGuard_Rehearsal_v2.pptx`: 14 slides to present and 7 backup slides, with real test output, ER diagram, privileges and limits | Aly: the first version was weak and lacked information |
| Team guide | Written for the first slides | Same guide, updated to the new slides, speakers and times (14:30) | It must match the slides |

### Sat 2 Jan 2027, 9:38 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| PR #1 (Eissa) | Open | Merged: status list scrolls when rotated, form buttons clear the navigation bar | Found in his screen-size check; 40 app tests pass |
| `badrawy/function-privileges` | Not merged | Merged: 0011 (new functions start closed), ticket 005, his two reports | 121 database checks pass; **0006, 0011 and 0010 not yet run on live** |
| Diagnosis screen | Change only on Aly's laptop | On `main` (`get_diagnoses`) | Needs 0010 on live: install the new APK only together with it |
| Rehearsal Mon 4 Jan | No slides | `docs/phase3/`: slides, team guide (read Parts 1 to 4) and `demo_refusals.sql` | Aly asked; speakers and times are proposed |

### Thu 31 Dec 2026, 15:09 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| N4 | Not started | `fetchDiagnoses` calls `get_diagnoses` instead of reading the table; analyzer clean, 40 app tests pass | 0010 empties the plain `notes` column, so the old read would show doctors no notes |
| N5 | Not started | Written in Badrawy's Word file (ticket 004); 3 rows wait for D2 and D7 | Ticket 004 merged with his branch |

### Thu 31 Dec 2026, 15:04 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| N2 | Not started | Badrawy's 0006 (GRANT/REVOKE) and 0010 (encrypted notes, masked view) merged into `main`; 108 test checks pass; not run on live | Badrawy finished D1 and D5 early; Aly asked to merge |
| Individual reports | None in the repo | Badrawy's CN5000 and CN5009 individual reports in `badrawy/` | Merged with his branches |

### Wed 30 Dec 2026, 20:21 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Team told | Owners only in the repo | Task list for Phase 3 and CN5009 sent to the group; both handovers point to it | Aly asked for the group message |

### Wed 30 Dec 2026, 20:17 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Phase 3 due date | Not known | Fri 8 Jan 2027, 23:59; rehearsal Mon 4 Jan | Dr Moataz's email of 22 Dec, relayed by Badrawy; Aly confirmed |
| Phase 3 owners (N2–N6, new N11) | All Aly | Badrawy: GRANT/REVOKE, pgcrypto, risk-to-control. Marwan: audit triggers, backup write-up, report. Aly: functions, transactions, running SQL and backup. Eissa: refused actions in the app. Judy: role tests | Badrawy asked for items 3 and 4; Aly chose the split |
| CN5009 dates (N9) | Risk register Sun 3 Jan, policies Tue 5 Jan | Thu 7 Jan and Fri 8 Jan | Badrawy and Marwan finish their Phase 3 parts first |

### Tue 29 Dec 2026, 17:33 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Plans | Table N1–N10 only | Step-by-step plan per module: `docs/cn5000/PLAN.md` and `docs/cn5009/PLAN.md` | Aly asked for exact steps |
| CN5009 tracking | In this page | Own log and handover in `docs/cn5009/`; this page keeps the CN5000 log | The modules are marked separately |

### Mon 28 Dec 2026, 14:14 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Header | Phase 2 due Fri 25 Dec | Phase 2 uploaded; next confirmed date is the final, 13/14 Jan | Phase 2 is handed in |
| Section 3 | Phase 2 items only | New "Now" table (N1–N10) for Phase 3 and the final; Phase 2 items kept as a record | Aly asked what is left |

### Fri 25 Dec 2026, 20:37 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| A9 (upload) | Open | Done: the 3 files in `submission/` uploaded to CN5000 Moodle | Phase 2 handed in before the 23:59 deadline |
| Team | 17 of 23 (74%) | 18 of 23 (78%) | A9 done |

### Fri 25 Dec 2026, 20:31 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Migration 0005 (indexes) on live Supabase | Not confirmed since 19 Dec | Run by Aly in the SQL Editor: "Success. No rows returned" | The report's section 4 describes these indexes, and the tutor can open the project |
| Final PDF | §10 per-member rows; cover TA "Safwa Ibrahim", tutor "Samy" | Cover: Dr Moataz Sami, TA Sarah Hany; §10 person-first ("What I did" / "How I used Claude"), Eissa's own wording; upload pack in `submission/` (gitignored) | Name corrections from Aly; teammates said the old table read as if Claude did everything (facts kept) |

### Fri 25 Dec 2026, 18:28 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Final PDF | v3 with placeholders in §10 | `share/CN5000_Phase2_RowGuard.pdf` | No v3 .docx was available, so Claude rebuilt only the §10 table on page 32 of the v3 PDF; pages 1–31 checked unchanged |
| A6, M6 | Open / not final | Done | Aly's row filled; final PDF made |
| §10 Eissa and Judy | "Drafted…/Claude (AI) operated…" | "I used Claude to…" | Aly's wording; the facts of what Claude did are kept |
| J3 | Open | Still open (cell shows a dash) | Judy did not send her cell |
| Team | 15 of 23 (65%) | 17 of 23 (74%) | |

### Thu 24 Dec 2026, 00:57 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Report | v2 (Tue 22) | v3 PDF + review copy + Marwan's defence notes v3 (Thu 24) | Marwan put in Eissa's §8, diagram and screenshots |
| E1, E2, E3 | In progress / Open / Open | Done | Eissa's §8, Figures 8.11 to 8.15 and his §10 row are in v3 (screenshots taken by Claude while he signed in; wording unchanged; both declared) |
| M3, M4 | Waiting / Mostly done | Done | Same |
| M6 | v2 not final | v3 not final | Left: Aly's §10 row, Judy's "what I checked" cell |
| Team | 10 of 23 (43%) | 15 of 23 (65%) | 5 items done |

### Wed 23 Dec 2026, 13:43 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Eissa's §8 file (branch `eissa/phase2-the-app`, commit `fa44c75`, Tue 23:40) | Unnumbered, 18 empty screenshot slots | Numbered 8.1–8.4, Figure 8.1 class diagram; §8.4 keeps Marwan's 8.2–8.12 and adds 8.13–8.15 (doctor Home, nurse Home, New patient) | Matches the Tue 22 decision. Wording otherwise unchanged, so the rewrite is not done yet; no screenshots pushed. E1 stays in progress |

### Tue 22 Dec 2026, 23:51 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Eissa's test logins | Not sent | Sent privately by Aly | Eissa now has the APK, the report and the logins: E1 and E2 are unblocked |

### Tue 22 Dec 2026, 23:43 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Eissa's request (APK, report) | Not sent | Sent privately by Aly | Eissa needs the new APK for E2 and Marwan's v2 report for E1 |

### Tue 22 Dec 2026, 23:42 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| "Decided (Tue 22)" reason for §8 | "his text is in his own words" | Drafted with Claude; Eissa rewriting and declaring it in §10 | Eissa corrected it himself (message to Aly). The decision to use his §8 stands |
| E1 | Waiting for "final" | Eissa rewriting his §8, then tells Marwan "final" | Same |
| E3 | Fill AI-use row | Must declare that Claude drafted §8 | Same |

### Tue 22 Dec 2026, 22:30 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| §8 The app | Marwan's text, Eissa to confirm | Eissa's own text and class diagram; Marwan's figures kept; credit Eissa | Aly's decision: Eissa defends §8 in the viva; his version is correct against the code and fixes two errors in the old §8 |
| E1 | Check Marwan's §8 | Confirm his own §8 is final | Follows the decision |
| M4 | Remove notes | Also swap in Eissa's §8 and Figure 8.1, update the cover credit | Follows the decision |

### Tue 22 Dec 2026, 20:40 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| M4 (notes) | Waiting | Mostly done; §8.4 note left | Marwan's v2 report (Tue 22): cover fixed, SR9 sentence updated, answered notes removed |
| M5 (Marwan's AI row) | Open | Done | Filled in v2 |
| M6 (final PDF) | Waiting | v2 PDF received, not final | Still has 4 placeholders (§8.4; Aly, Eissa, Judy §10 rows) |
| E1 (check §8) | Open | In progress | Eissa pushed his own section, class diagram and checklist to `eissa/phase2-the-app`; asked Aly for the APK, logins and report |
| Team total | 9 of 23 (39%) | 10 of 23 (43%) | M5 done |

### Tue 22 Dec 2026, 13:59 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Section 3 | Per-person tables only | Adds "Progress at a glance": done/left per person, team total (9 of 23, 39%), Phase 2 by effort (~90%), whole project (~35 of 80, 44%) | Aly asked for the workload and remaining tasks in one place |

### Tue 22 Dec 2026, 13:24 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| A4 (SR9) | Open | Done: built in the app (`app/lib/idle_sign_out.dart`), 40/40 app tests | Aly chose to build it, not list it as future work |
| A5 (surname) | Open | Done: the cover must say **Ghonaim** (it says Ghoneim) | Aly confirmed the spelling |
| A8 (app zip) | Open | Done, in `share/` | Built from Git-tracked files only, then checked for `.env`, `build/` and keys |
| A2, A3 | Open | Still open; facts checked | Every key, index, trigger and number in §2 and §4 matches the migrations; only Aly's own wording is left |
| E2 (screenshots) | From the APK of Wed 16 | From the new APK of Tue 22 | The app changed (SR9) |

### Sat 19 Dec 2026, 18:15 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| `HANDOVER.md` | none | Full handover for a new Claude Code session (rules, state, architecture, commands, what's left, decisions, risks), linked from the top of this page | Aly asked for a complete handover so a fresh session can continue the work |

### Sat 19 Dec 2026, 14:20 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Judy's place on the team | Credit depends on the TA's written confirmation | Officially on the team | Confirmed (Aly, Sat 19) |
| A7 (chase the TA about Judy) | Open | Done | Confirmed |
| M6 (which report file) | "with Judy" version only if confirmed | Use the "with Judy" version | It has Judy on the cover (name, ID, role) and in §9 and §10 |

### Sat 19 Dec 2026, 14:16 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Phase 2 deadline | Fri 18 Dec, 23:59 (passed) | **Fri 25 Dec, 23:59** | Extended (Aly, Sat 19). 23:59 assumed, as before |
| Internal target | none | Everything to Aly by Wed 23 Dec, 22:00 | Leaves two days for the final check and upload |
| A1 (find out about the deadline) | Open | Done | Extension confirmed |

### Sat 19 Dec 2026, 14:12 (Aly + Claude)
| What changed | From | To | Why |
|---|---|---|---|
| Item 7 (Marwan: schema + queries) | Unknown | Done | §3 and §5 are in his report (received Sat 19, 13:50) |
| Item 9 (full report) | Unknown | Draft received, 32 pages | Marwan sent the `.docx`, PDFs, `.sql` and defence notes. It still has notes for Aly, Eissa and the tester to resolve |
| Item 2 (Supabase screenshots) | Not in repo | Optional | Marwan produced every database figure on a local PostgreSQL 16 copy, and the report says so |
| Items 3, 4 (Normalisation, Indexes) | Draft / waiting | In the report; Aly must rewrite or confirm | Marwan built §2 from Aly's draft and wrote §4 |
| Item 5 (Eissa: the app) | Unknown | Marwan wrote §8; Eissa checks it + sends 3 screenshots | Nothing came from Eissa, so Marwan wrote it from the code |
| Item 11 (combined `.sql`) | Not built | Built by Marwan, checked | It contains 0001→0005 and `queries.sql` unchanged and runs with no errors on an empty database |
| Header | "Due Fri 18 Dec, 23:59" | "Was due Fri 18 Dec; time has passed; Aly checking for an extension" | The deadline passed before the report was complete |
| Section 3 | One numbered table with Thu 17 / Fri 18 times | A to-do table per person (Aly, Eissa, Marwan, Badrawy, Judy) | Most old items are done; what is left is answering the notes in Marwan's draft |
| `docs/phase2/screenshots/04-db-staff-logins-linked.png` | Full browser window | Cropped to the results table | The full window showed the Supabase project ID and personal bookmarks on a public repo. The old image is still in Git history |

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

