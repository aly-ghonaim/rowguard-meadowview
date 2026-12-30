# CN5000 Database Systems: plan for Phase 3 (20 marks) and the final (24 marks)

Written Tue 29 Dec 2026. Module tutor: Dr Moataz Sami. TA: Sarah Hany. Times are Cairo time.
Phase 3 owners agreed Wed 30 Dec; final-portfolio owners are still proposed. Status and change log: root [`README.md`](../../README.md). The shared timeline and demo script are in [`../cn5009/PLAN.md`](../cn5009/PLAN.md), sections 4 and 5.

**Phase 3 is due Fri 8 Jan 2027, 23:59. Rehearsal Mon 4 Jan** (Dr Moataz's email of Tue 22 Dec, relayed by Badrawy on Wed 30 Dec; Aly confirmed). Check in the email what the rehearsal covers. Wed 6 and Thu 7 Jan are university holidays.

**Only Aly runs SQL on the live project.** Everyone else writes a migration file, sends it to Aly privately, and Aly runs it after `npm test` passes. Each owner writes the report section for their own step and must be able to explain it in the viva.

Rules: one migration per change, never edit an old one, `npm test` in `supabase/tests` after each, RLS on for every table. Each step gets a ticket in `tickets/` before coding.

## Phase 3 steps

| # | Step | Brief item | Owner | Due | Done when |
|---|---|---|---|---|---|
| D1 | `0006`: remove the default table privileges (incl. TRUNCATE), grant back only what the matrix allows | 3 | Badrawy writes, Aly runs | SQL to Aly Fri 1 Jan, 22:00 | `anon` can touch nothing; TRUNCATE refused; all old tests pass |
| D2 | `0007`: audit log and triggers | 2 | Marwan writes, Aly reviews and runs | SQL to Aly Fri 1 Jan, 22:00 | A diagnosis save creates a log row; nobody can change the log from the app |
| D3 | `0008`: version column and safe status change | 1, 5 | Aly | Sat 2 Jan | Two sessions change one appointment; the second is refused |
| D4 | `0009`: new patient plus booking as one transaction | 1, 5 | Aly | Sun 3 Jan | If the booking fails, no patient is left behind |
| D5 | `0010`: encrypt diagnosis notes with pgcrypto; masked patient view | 4 | Badrawy writes, Aly runs | SQL to Aly Sun 3 Jan, 22:00; live Mon 4 Jan | A raw table read shows no readable notes; the doctor still reads them in the app |
| D6 | App: Aly calls D3 and D4 with `rpc()`; Eissa shows one refused action per role on screen | 1 | Aly, Eissa | Tue 5 Jan, 22:00 (app freeze) | App tests pass; each role shows one refused action |
| D7 | Backup and tested restore: Aly runs `pg_dump` and the restore; Marwan writes RPO/RTO and how the backup is protected | 6 | Aly, Marwan | Run Tue 5 Jan; write-up Wed 6 Jan | A fresh project is restored, row counts match, time measured |
| D8 | Risk-to-control table, permission matrix updated | 4 | Badrawy | Tue 5 Jan, 22:00 | Every matrix cell matches a GRANT and a policy |
| D9 | Test every role again, refused actions included | all | Judy | Thu 7 Jan, 22:00 | Log complete with screenshots |
| D10 | Phase 3 report assembled from each owner's section | all | Marwan | Thu 7 Jan, 22:00 | Every step has text, proof and an AI-use row |
| D11 | Final check and upload | all | Aly | Fri 8 Jan, by 20:00 | Uploaded and shows "Submitted for grading" |

Brief items: 1 PL/pgSQL with exception handling via `rpc()`, 2 audit triggers, 3 GRANT/REVOKE, 4 pgcrypto and risk-to-control table, 5 transactions and optimistic locking, 6 backup with tested restore.

**Written once, used for CN5009 too:** D8 becomes the CN5009 control table (W5) and the controls column of the risk register (W2); D7's RPO/RTO and restore steps go into the backup policy and procedure 5 (W6); D9 feeds the test section (W7); F2 is also the CN5009 ethics section.

### Details

**D1 (Badrawy writes, Aly runs).** Revoke everything on all tables from `anon` and `authenticated`, then grant back only what the matrix allows. Keep the column limits on `staff` (nobody writes `user_id`) and the manager view. Change default privileges too, so new tables start closed. *Stops:* one forgotten RLS policy exposing a table.

**D2 (Marwan writes, Aly runs).** Table `audit_log`: time, staff id, table, row id, action, names of the changed columns. **Do not copy the values**: the admin reads this log and must never see health data. The trigger function is `SECURITY DEFINER` with an empty `search_path`; the app gets no insert, update or delete on the log. *Stops:* "it wasn't me" (SR4). *Limit:* reads are not logged, because triggers fire only on writes.

**D3.** `appointment.version` goes up by 1 on every update. Function `set_appointment_status(id, status, version)` updates only if the version still matches, otherwise it raises a clear error. *Stops:* two receptionists overwriting each other. Also show a deadlock from two SQL sessions for the report.

**D4.** Function `register_and_book(...)`, called by reception. It catches `unique_violation` and `check_violation` and raises a friendly message, so everything rolls back. Keep it `SECURITY INVOKER`, so RLS still applies. *Stops:* half-finished records.

**D5 (Badrawy writes, Aly runs).** pgcrypto on `diagnosis.notes`. Passwords are already hashed by Supabase Auth. **Decision for Aly:** where the key lives. Suggestion: Supabase Vault, never in a migration (the repo is public). First check that Vault works on our free project. *Stops:* reading notes from a stolen backup. *Does not stop:* someone who controls the whole project.

**D7.** State the RPO (24 hours, SR5) and an RTO we have measured. Logins live in Supabase's `auth` schema, so check whether the backup includes them; if not, write down how they are recreated. Never commit a backup or the database password.

## Final portfolio (24 marks)

| # | Step | Owner | Due |
|---|---|---|---|
| F1 | List all Phase 1 and Phase 2 feedback and fix each point | Section owners | Sat 9 Jan, 12:00 |
| F2 | Privacy, legal and ethics: UK GDPR, DPA 2018, masking, RLS | Badrawy | Sat 9 Jan, 12:00 |
| F3 | Phase 3 sections revised for the portfolio | Each Phase 3 owner | Sat 9 Jan, 12:00 |
| F4 | One-page personal reflection, in your own words | Everyone | Sat 9 Jan, 12:00 |
| F5 | Portfolio of 3,000 to 4,000 words plus appendices | Marwan | Sun 10 Jan, 22:00 |
| F6 | One `.sql` file with all migrations, tested on an empty database | Aly | Sun 10 Jan |
| F7 | Mock viva: 10 questions each on your own section | Everyone | Mon 11 and Tue 12 Jan |

**If time runs out, cut in this order:** masked view, then the encryption part of D5 (explain it as future work). Never cut D1, D2, D4 or D7.
