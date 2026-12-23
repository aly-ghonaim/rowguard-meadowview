# Eissa: E1, E2, E3 checklist (due to Aly Wed 23 Dec, 22:00)

> **Done on Wed 23 Dec.** This was the working checklist. The final files and notes are in `Eissa_note_for_Marwan.md`.

Facts checked by Claude against `app/lib/` and `supabase/migrations/` at `da7355e`.
Not checked: Marwan's §8 itself, because the report is not in this repo.

## E1. Check Marwan's §8

Open §8 beside this list. Tick what matches and tell Marwan what doesn't.

**Screen table**

| Screen | Role | Reads | Writes | Req. |
|---|---|---|---|---|
| Sign in | all 5 | none (Supabase Auth) | none | SR3 |
| Home | receptionist, doctor, nurse | staff, appointment, patient (name), clinic | none | FR2, SR7 |
| Home | manager | staff (own row), clinic_appointment_stats (view) | none | FR7, SR7 |
| Home | admin | staff | none | SR7 (staff overview for FR8) |
| Today's appointments | receptionist, doctor (own), nurse (all today) | appointment, patient (name), clinic, staff (doctor name) | appointment.status, receptionist only | FR2, FR4 |
| Book appointment | receptionist | patient, clinic, clinic_session, staff (doctors), appointment (through `available_slots`) | appointment | FR1, SR8a |
| New patient | receptionist | patient (the new row) | patient | FR3 |
| Record vital signs | nurse | vital_signs, staff (nurse name) | vital_signs | FR5, SR8b, SR11 |
| Diagnosis | doctor (own patients) | vital_signs, diagnosis, staff (nurse name is hidden by RLS) | diagnosis | FR6, SR1, SR2, SR8a |

**Easy to get wrong**

- [ ] Booking has **5** steps: patient, clinic, doctor, day, time. The clinic is step 2.
- [ ] Refusing BP 80/120 is **FR5** (CHECK `vital_signs_bp_order_chk`). SR8b is "only a nurse can record".
- [ ] The app checks 80/120 first; the database CHECK refuses it too if the app is bypassed.
- [ ] SR9 **is built**: sign-out after 5 minutes without a touch. It must not be called "future work". Typing on a hardware keyboard does not count as a touch.
- [ ] No "Clinic statistics" or "Add staff" screen, and no "Coming next" tiles.
- [ ] Admin Home counts doctors, nurses, receptionists and deactivated staff. It does not count managers or admins.
- [ ] The nurse tapping a row to open Record vital signs was **already in the Phase 1 wireframe**. Only the doctor's tap to Diagnosis is new.
- [ ] The Supabase dashboard skips RLS. When the admin adds staff there, the CHECK on `role` still applies, but the RLS policies do not.

**Class diagram (Figure 8.1)**

- [ ] 7 classes, with `clinic_session` (session_id, clinic_id, doctor_id, weekday, starts, ends)
- [ ] `clinic` has no `opening_hours`; `staff` has `email`
- [ ] clinic 1 to 0..* clinic_session, and staff 1 to 0..* clinic_session (doctor_id)

## E2. Screenshots, from the NEW APK (Tue 22 Dec)

| # | Sign in as | Screen | Needed |
|---|---|---|---|
| 1 | doctor1 | Home | yes |
| 2 | nurse1 | Home | yes |
| 3 | reception1 | Book appointment, then New patient | yes |
| 4 | manager1 | Home | if you can |
| 5 | admin1 | Home | if you can |

Check each one: no password, no key, no real name. Leave the New patient form empty or use made-up details.

## E3. AI-use row

Your own words, and only what is true. See the chat for a starting point.
