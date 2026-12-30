# CN5009 Mental Wealth: plan for the team project (40 marks)

Written Tue 29 Dec 2026. Module tutor: Dr Marwa Soliman. TA: Safwa Ibrahim. Times are Cairo time.
Owners are **proposed**; Aly confirms them. Progress is recorded in [`LOG.md`](LOG.md). The database module has its own plan: [`../cn5000/PLAN.md`](../cn5000/PLAN.md).

**We plan for Wed 13 Jan 2027, 10:00** (it may be Thu 14 Jan).

## 1. Ask first (W0, Aly, by Wed 30 Dec)

The assessment plan lists what is marked, but not how to hand it in. Ask Safwa Ibrahim:

1. Is our demo in the joint slot on 13 or 14 Jan, and which day? (The assessment plan says Week 12.)
2. Do we upload a report? If so: which file types, word limit, deadline and Moodle page?
3. The plan says "80% of the Final Application Demonstration & Discussion before the final exam". What must be shown, and when?
4. Can the CN5009 report reuse figures and tables from our CN5000 report if we say so?
5. The module teaches Firebase and SQFLite. Is Supabase alone fine for the app?

**Until we get answers, we assume:** one PDF report plus the live demo, ready by Mon 11 Jan, 20:00.

## 2. Where the 40 marks are

| # | Criterion | Marks | We already have | Missing | Owner |
|---|---|---|---|---|---|
| W1 | Problem, target users, business significance | 3 | One paragraph in the Phase 2 report §1 | The written section | Judy |
| W2 | Risk assessment, risk register, business impact | 5 | 14 risks (Phase 1 §1) | Likelihood, impact, priority, mitigation, business impact | Badrawy |
| W3 | Architecture, database design, UI/UX | 4 | ER model, class diagram, wireframes, screenshots | Architecture diagram, design decisions, responsive layout check | Eissa |
| W4 | **Working app and demo** | **10** | Working app, 5 roles | Phase 3 features, checks on small, large and rotated screens, demo script | Aly, Eissa |
| W5 | Security rules and controls | 5 | RLS, login, idle sign-out, validation | Phase 3 controls, one control table | Aly |
| W6 | **Written policies and procedures** | **5** | Nothing | All of it | Badrawy (policies), Marwan (procedures) |
| W7 | Testing, accessibility, technical docs | 4 | Test log TC01–TC11, part of an accessibility check | Usability test, full accessibility check, user guide | Judy, Marwan |
| W8 | Presentation, discussion, individual contribution | 4 | Nothing | Slides, rehearsals, contribution table | Everyone |

**Biggest gaps:** W6 starts from zero, and no usability test exists. The app (W4) is worth most, so it must stay stable: no new features after Tue 5 Jan.

## 3. Exact steps

### W1 Problem and users (Judy), due Fri 1 Jan, 22:00
1. Write the problem in 3 sentences: who is harmed, how, and what it costs. Our problem: in a shared clinic system, staff can open health records they have no reason to see.
2. Make a table of the 5 roles: what each needs to do, and what each must never see. Source: Phase 1 role table.
3. Add other stakeholders: patients, hospital management, the data protection officer, the regulator (ICO).
4. Write 4 or 5 objectives that can be checked yes/no.
5. Add half a page on business significance, with 1 or 2 **real, cited** sources (ICO or NHS). Open every source yourself.

**Done when:** someone outside the team reads it and can say what the app is for.

### W2 Risk and business impact (Badrawy), due Thu 7 Jan, 22:00
1. Start from the 14 risks in Phase 1 §1. Update number 8 (opening hours are now in `clinic_session`).
2. Score likelihood 1–5 and impact 1–5, and write one line defining each number. Score = likelihood × impact.
3. Sort by score: 15–25 high, 8–14 medium, 1–7 low.
4. For each risk add: control, status (built / Phase 3 / not covered), owner, and the score after the control.
5. For the top 5 write the business impact: patient harm, legal, money, reputation, clinic downtime.
6. Draw the 5×5 risk grid.
7. Name at least 2 risks we do **not** fully cover. Markers trust an honest register.

Format example (your own scores must come from your own reasoning):

| Risk | L | I | Score | Control | After | Business impact |
|---|---|---|---|---|---|---|
| Lost phone left unlocked | 3 | 4 | 12 | Sign-out after 5 minutes | 6 | A stranger reads patient details; the breach may have to be reported |

**Done when:** every risk has all columns, and Badrawy can defend any score aloud.

### W3 Architecture and UI/UX (Eissa), due Sun 3 Jan, 22:00
1. Draw one architecture diagram: phone → Supabase Auth → API → RLS → tables. Mark the security boundary at the database.
2. Table of 6 design decisions with reasons (clinic-first booking, clinic colours with names, 12-hour UK time, role dashboards, database-enforced rules, no patient data stored on the phone).
3. Wireframe and final screen side by side for 3 screens.
4. Table of validation rules: field, rule in the app, rule in the database.
5. **Responsive check:** run every screen on a small phone, a large phone and rotated. No screen code adapts to width today, so list anything that overflows and send it to Aly by **Sat 2 Jan, 20:00**.

**Done when:** every screen has been checked at 3 sizes, with screenshots.

### W4 App and demo (Aly, Eissa), app frozen Tue 5 Jan, 22:00
1. By Fri 1 Jan: open the app and sign in, so the free Supabase project doesn't pause after a week without use.
2. Fix what W3 step 5 found.
3. Connect the Phase 3 functions (CN5000 plan, step D6).
4. Try the 5-minute sign-out on the emulator.
5. Give each test login its own password. Never write them in the repo.
6. Run `flutter analyze` and `flutter test`, build the APK, and install it on 2 real phones.
7. Record a backup video of the full demo (fake data, no passwords visible).

**Done when:** the demo script in section 5 runs from start to finish twice without a problem.

### W5 Security controls (Aly), due Fri 8 Jan, 22:00
1. Write one control table: threat → control → where it is (file or screen) → proof (test or screenshot). Use Badrawy's risk-to-control table from CN5000.
2. Cover: login, roles and RLS, input validation, SQL injection, idle sign-out, deactivated staff, key handling, audit log.
3. Take 3 screenshots of the system refusing something.
4. List the limits, for example that screenshots on the phone are not blocked.

**Done when:** every row points to proof that exists.

### W6 Policies and procedures, due Fri 8 Jan, 22:00
**Policies (Badrawy), one page or less each:** purpose, who it applies to, rules, who is responsible, what happens if broken, review date.
1. Access control (roles, least privilege, joiners and leavers)
2. Passwords and login (no shared logins)
3. Patient data handling and privacy
4. Mobile device use (lost phone, idle sign-out)
5. Backup and recovery (same RPO and RTO numbers as CN5000)

**Procedures (Marwan), numbered steps a new employee can follow:**
1. Add a staff member
2. Remove a leaver the same day
3. Report a lost phone
4. Respond to a suspected data breach (include the 72-hour ICO rule)
5. Restore the database from a backup (copy the steps Aly really tested)
6. Report a security weakness (responsible disclosure)

**Done when:** each policy rule names the app or database control that enforces it, or says "staff rule only"; and Judy can follow each procedure without help.

### W7 Testing, accessibility, documents, due Fri 8 Jan, 22:00
**Judy:**
1. After the app freeze, repeat TC01–TC11 on the new APK. Add tests for idle sign-out, the new functions and the audit log.
2. Accessibility on **every** screen and role: largest font, TalkBack, colour not the only signal, contrast (4.5:1 for text), button size (48 dp). Phase 2 checked only some screens.
3. **Usability test:** 3 to 5 people outside the team, with fake data. Tasks: book an appointment, record vital signs, sign out. Record time, errors, what confused them, and an ease score 1–5. Ask permission first and record no names.
4. Write what we changed because of it.

**Marwan:**
5. User guide: one page per role with screenshots.
6. Technical page: how to install, run, test and rebuild (from `docs/phase2/setup.md`).

**Done when:** every test has expected, actual, pass/fail and a screenshot. Failed tests stay in the log.

### W8 Report, slides, contribution
1. **Planning section (Judy), Fri 8 Jan:** scope, milestones, roles, progress tracking. Source: the change log in `README.md`.
2. **Ethics section (Judy), Fri 8 Jan:** privacy, access boundaries, responsible disclosure, fake data, our own use of AI. Use the GDPR text written for CN5000; don't write it twice.
3. **Assembly (Marwan), Sat 9 Jan, 22:00:** report in the order W1 to W8, then the AI-use appendix.
4. **Executive summary (Marwan), Sat 9 Jan:** one page for a non-technical manager: risks, consequences, controls, value, 3 recommendations. Write it last.
5. **Contribution table (everyone), Sat 9 Jan:** what I made, where it is, what I can explain.
6. **Slides (Eissa), Sat 9 Jan, 22:00:** 8 or fewer, for both modules.
7. **Review (Aly) and proofread (Judy), Sun 10 Jan.**

## 4. Timeline for both modules

| Date | CN5009 | CN5000 |
|---|---|---|
| Wed 30 Dec | W0 questions sent | Phase 3 date known (Fri 8 Jan, 23:59); Phase 3 owners agreed |
| Fri 1 Jan, 22:00 | W1; Supabase opened | D1 (Badrawy) and D2 (Marwan) SQL to Aly |
| Sat 2 Jan, 20:00 | W3 screen-size problems to Aly | D3 |
| Sun 3 Jan, 22:00 | W3 | D4; D5 SQL (Badrawy) to Aly |
| **Mon 4 Jan** | | **Rehearsal**; D5 live |
| **Tue 5 Jan, 22:00** | **App frozen (W4)** | D6, D8; D7 backup run |
| Wed 6 – Thu 7 Jan | University holiday; usability test if people are free; W2 (Thu 7, 22:00) | D7 write-up (Wed 6); D9 and Phase 3 report (Thu 7, 22:00) |
| **Fri 8 Jan** | W5, W6, W7, planning and ethics (22:00) | **Phase 3 upload by 20:00 (due 23:59)** |
| Sat 9 Jan | Report, summary and slides to Aly (22:00) | F1–F4 (12:00) |
| Sun 10 Jan | Review, proofread, **rehearsal 1** | Portfolio draft F5 (22:00); F6 |
| **Mon 11 Jan, 20:00** | **Everything final** | **Everything final** |
| Tue 12 Jan | **Rehearsal 2**; spare day | Same |
| **Wed 13 Jan, 10:00** | **Demo** (or Thu 14) | **Demo** (or Thu 14) |

Phase 3 is due Fri 8 Jan, so CN5000 work comes first until then. W2 moved from Sun 3 to Thu 7 Jan and W6 from Tue 5 to Fri 8 Jan, because Badrawy (D1, D5, D8) and Marwan (D2, D7, D10) now have Phase 3 parts. W1, W3 and W7 don't depend on Phase 3 and keep their dates.

## 5. Demo script (15 minutes, shared by both modules)

| Min | Who | What |
|---|---|---|
| 0–2 | Judy | The problem and who is harmed |
| 2–4 | Badrawy | Top 3 risks and their business impact |
| 4–8 | Eissa | Live app: reception books, nurse records, doctor diagnoses |
| 8–11 | Aly | Three live refusals: reception and a diagnosis, a double booking, a deactivated login; then the audit log |
| 11–13 | Marwan | One policy, one procedure, the restore test |
| 13–15 | Aly | Business value, limits, what comes next |

Bring: 2 charged phones, laptop with emulator, the backup video, a mobile hotspot. Open Supabase that morning.

## 6. Left out on purpose
- **Offline storage (SQFLite):** it would keep patient data on a phone that can be lost, against our main security idea. Reopen only if Safwa says it is required.
- **Firebase:** the joint project uses Supabase.
- **Admin "Add staff" screen:** dropped on 16 Dec. Build it only if D1 to D7 finish early.
