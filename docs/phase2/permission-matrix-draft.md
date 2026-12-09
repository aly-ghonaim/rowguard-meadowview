# Permission matrix: DRAFT for Badrawy (Wed 9 Dec)

Badrawy: this draft was made straight from our security rules in `supabase/migrations/0002` to `0004`. **Check every cell yourself** before it goes in the report: find the policy named in §4, read its `using` / `with check` line, and make sure you can say in one sentence why the cell is what it is. Then rewrite it in your own words for the "Roles and permission matrix" section. Ask Aly about anything that doesn't make sense.

## 1. How to read it

- **R** = read (SELECT), **I** = add (INSERT), **U** = change (UPDATE), **D** = delete (DELETE).
- **—** = nothing: the database returns no rows, or refuses the change.
- Words in brackets are the condition. For example, **R (own)** means a doctor reads only rows for appointments where they are the doctor.
- **"Not signed in"** covers the app's public key with no login, a login with no staff row, and a **deactivated** staff member (`is_active = false`). For all three, `current_staff_role()` returns nothing, so every rule is false (SR3, SR7).

## 2. The matrix (roles × tables × actions)

| Table | receptionist | doctor | nurse | manager | admin | not signed in |
|---|---|---|---|---|---|---|
| `clinic` | R | R | R | R, U | R | — |
| `clinic_session` (weekly schedule) | R | R | R | R, I, U, D | R | — |
| `staff` | R (own row + active doctors) | R (own row) | R (own row + active doctors) | R (own row + active doctors) | R (all), I, U (not own row; only name, role, email, active) | — |
| `patient` | R, I, U | R (own patients) | R (patients with an appointment today) | — | — | — |
| `appointment` | R, I, U | R (own) | R (today) | — | — | — |
| `vital_signs` | — | R (own patients) | R (today), I (today, under own name) | — | — | — |
| `diagnosis` | — | R, I (own patients, under own name) | — | — | — | — |
| `clinic_appointment_stats` (view) | — | — | — | R (counts only, no names) | — | — |

**Delete:** no role may delete appointments, patients, vital signs, diagnoses or staff. A booking is cancelled by setting its status to `cancelled`, and a leaver is deactivated, never erased, so the history stays (integrity). The only delete in the app is the manager removing a session from the weekly schedule.

## 3. Database functions (who can call them)

| Function | Who can call it | What stops misuse |
|---|---|---|
| `available_slots(clinic, doctor, day)` | any signed-in staff | Runs with the caller's own rights, so RLS still applies |
| `current_staff_role()` / `current_staff_id()` | any signed-in staff (used inside every rule) | They only ever return the caller's **own** role and id |
| `link_staff_login()` (trigger) | nobody; it runs by itself when a login is confirmed | EXECUTE revoked from everyone |
| `check_appointment_slot()` / `check_session_overlap()` (triggers) | nobody; they run on every booking or schedule change | EXECUTE revoked from everyone |

## 4. Where each cell comes from (for checking)

| Table | Policy name (file) | Requirement |
|---|---|---|
| clinic | `clinic_read_staff`, `clinic_update_manager` (0003) | |
| clinic_session | `clinic_session_read_staff`, `clinic_session_write_manager` (0004) | |
| staff | `staff_read_own` (0002), `staff_read_doctors` (0004 replaces 0003), `staff_read_admin`, `staff_insert_admin`, `staff_update_admin` (0003) | FR8, SR6 |
| patient | `patient_read`, `patient_insert_reception`, `patient_update_reception` (0003) | FR1, FR3, SR2 |
| appointment | `appointment_read`, `appointment_insert_reception`, `appointment_update_reception` (0003) | FR1, FR2, FR4, SR2 |
| vital_signs | `vital_signs_read`, `vital_signs_insert_nurse` (0003) | FR5, SR8b, SR11 |
| diagnosis | `diagnosis_read_own_doctor`, `diagnosis_insert_own_doctor` (0003) | FR6, SR1, SR2, SR8a |
| stats view | `clinic_appointment_stats`, filtered by role inside the view (0003) | FR7 |

## 5. Rules that are NOT in the matrix but matter (say them in the defence)

1. **Nobody can write `user_id` or `staff_id` on `staff`, not even the admin.** Column privileges allow only name, role, email and active. Only the login-link trigger sets `user_id`. Otherwise an admin could attach their own login to a doctor's row and act as that doctor.
2. **The admin can't change their own row**, so nobody can promote themselves.
3. **`recorded_by` is filled by the database from the login** (vital signs, diagnosis), and the rule refuses any other value. Nobody can save readings under a colleague's name.
4. **Bookings must fit the doctor's schedule:** a trigger refuses times outside a session, off the 30-minute grid, or for a non-doctor (SR8a). A partial unique index refuses double bookings.
5. **Public sign-ups are turned off** (Supabase dashboard). Only the admin creates logins.

## 6. Proof it works

The automatic test `supabase/tests/rls.test.mjs` signs in as every role, plus a deactivated nurse, a stranger and no login, and counts what each one can read and change. Every cell above is checked there. Run `npm test` in `supabase/tests`, screenshot the output, and put it in the report as evidence. Judy's test log (TC01 to TC11) shows the same refusals from inside the app.

## 7. Gap to fix in Phase 3 (be ready if asked)

Supabase gives the `anon` and `authenticated` roles **full table privileges by default**, and we haven't revoked them. Today that is safe because RLS blocks every row. But RLS is our **only** layer: if someone ever turned RLS off on one table, the app's public key could read it.

Phase 3 fix (least privilege, CLAUDE.md rule 6): `REVOKE ALL` on every table from `anon`, then `GRANT` to `authenticated` only the actions in the matrix above (e.g. no DELETE except on `clinic_session`). This also removes `TRUNCATE`, which RLS does not cover.
