# RowGuard schedule: Tue 1 Dec 2026 to Thu 14 Jan 2027

Phase 1 is due **Fri 4 Dec, 23:59**. The project is now marked out of **80** (Phase 1: 16, Phase 2: 20, Phase 3: 20, Final: 24), and the final submission and defence are on **13–14 Jan 2027**, not 18 Dec. Our sections are written; this week we add the few things the tutors' clinic deck showed markers look for, then assemble and upload. Reply "done" in the group when you finish each task. Every file named here is in our repo, `rowguard-meadowview`.

## The big dates

| Date | What |
|---|---|
| **Tue 1 Dec** | Department confirmed. If it is **not** Outpatient Appointments, Aly tells everyone before anyone edits anything |
| **Fri 4 Dec, 23:59** | **Phase 1 due** (16 marks): PDF + `.sql`, uploaded by Aly |
| Sat 5 – Fri 11 Dec | Week 11: Phase 2 starts; joint demo dry-run (formative) |
| To be announced | Phase 2 (20 marks) and Phase 3 (20 marks) deadlines |
| Wed 6 – Thu 7 Jan | University holiday (greyed out on the exam timetable) |
| **Wed 13 or Thu 14 Jan 2027, 10:00–16:00, Lab 323** | **Final (24 marks): portfolio + `.sql` submitted, 15-minute presentation with the app running live, then red-team questions.** Both tutors' slot on the exam timetable. Our exact day is still to be confirmed |

## This week: Phase 1 finishing plan

### Tue 1 Dec (today)
- **Aly:** confirm the department. Run our `.sql` file in the Supabase SQL editor and fix anything it reports. The tutors check that it "actually runs".

### Wed 2 Dec: everyone does their own fix
| Who | Task | Why the marker cares |
|---|---|---|
| **Eissa** | Add a **"Must NOT display:"** line to the label of all 6 wireframes (and the spare Sign in screen). Example for Book appointment: *Must NOT display: diagnosis, vital_signs*. Export a new `e2.zip` | The deck says this line "becomes a column privilege in Phase 3" and proves we understood the department |
| **Badrawy** | 1) Add a column **"How the database knows"** to the role table: `staff.role = 'receptionist'`, `'doctor'`, `'nurse'`, `'manager'`, `'admin'`, plus `staff.is_active = true`. 2) Reword threats 7 and 14 as *someone doing something* (e.g. "An attacker encrypts the database with ransomware") | The deck calls this column "the one people skip", and says a threat must be a person acting |
| **Aly** | Expand the exposure note: one or two sentences for **each Confidential and Restricted column** (who may read it and why). Remove "(DRAFT)" | The deck's model answer has one short note per C and S attribute |
| **Marwan** | Update the report to the final SQL: `observation` → `vital_signs` everywhere, the `is_active` row, the "except cancelled bookings" index, delete the "Cancelled slots" paragraph, re-paste the SQL listing. Use `er-model-sensitivity.png` as Figure 3.1 | The report still shows the old table name, so it disagrees with our SQL |

### Thu 3 Dec: last pieces to Marwan
| Who | Task |
|---|---|
| **Marwan** | 1) Add a comment naming the requirement beside each rule in the SQL (e.g. `-- FR1: one doctor per slot`, `-- FR3: NHS number is 10 digits`). 2) Under Query 3, add one sentence: *γ (grouping) and ⟕ (left outer join) are extended relational algebra, not pure relational algebra.* 3) Paste in Eissa's and Badrawy's updated sections and the exposure note; delete every "PASTE HERE" box |
| **Everyone, by 18:00** | Send Marwan your full name, student ID and AI-use note (what you used AI for and what you changed, or "No AI used") |
| **Marwan, by 22:00** | Send Aly the assembled `CN5000_Phase1_RowGuard.pdf` and `CN5000_Phase1_RowGuard.sql` |

### Fri 4 Dec: check and upload
| Time | Task |
|---|---|
| By 14:00 | Aly checks the PDF against the marking checklist. Judy gives it a fresh read for name mismatches and missing captions |
| By 18:00 | Fixes from the check are done |
| **20:00** | **Aly uploads** on Moodle → CN5000 → Assessment and Feedback → "Phase 1 - Conceptual and Logical Design (20 marks)" |
| 23:59 | Deadline (our safety margin) |

## After Phase 1

| When | What | Who |
|---|---|---|
| Sat 5 – Sun 6 Dec | Everyone installs Flutter + Android Studio and gets the emulator running. Tell Aly if your laptop can't | All |
| Week 11 (5–11 Dec) | Create the team Supabase project from our `.sql`, Flutter project, sign-in screen; joint demo dry-run | Aly, Eissa |
| Week 11 (5–11 Dec) | Permission matrix (which role can do what to which table) | Badrawy |
| Week 12 (12–18 Dec) | Core screens, security rules (RLS), audit log, backup test | All |
| Late Dec – early Jan | Portfolio writing; each member's one-page reflection; fix anything from feedback; rehearse the 15-minute demo and red-team questions | All |
| **Wed 13 / Thu 14 Jan** | **Final: submit portfolio + `.sql`, live demo + defence, Lab 323** | All |

The Phase 2 and Phase 3 deadlines are not announced yet. When they are, this plan will be updated.

## The rules that don't bend
- Fake data only. Never share the Supabase secret (`service_role`) key.
- You must be able to explain every section credited to you; the defence will ask.
- Declare any AI use to Marwan for the appendix.
