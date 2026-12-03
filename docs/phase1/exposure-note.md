# §3 Exposure note

Every Confidential and Restricted column, who may read it, and why. Phase 1 records the decision; Phase 3 enforces it in the database with Row-Level Security, so the app cannot show more than this even if its screens are wrong.

| Column | Level | Who may read it | Why |
|---|---|---|---|
| `patient.nhs_number` | Confidential | receptionist; doctor (own patients) | Reception needs it to find a patient and stop duplicates; the doctor needs it to be sure they have the right person. It links every NHS record a person has, so the nurse, manager and admin never see it. |
| `patient.full_name` | Confidential | receptionist; doctor (own patients); nurse (today's list, name only) | Needed to book, treat and call the patient in. The manager sees numbers only and the admin manages staff, so neither needs it. |
| `patient.date_of_birth` | Confidential | receptionist; doctor (own patients) | Reception uses it to confirm identity at booking; age can change treatment. Together with the name it identifies a person, so the nurse's list leaves it out. |
| `patient.phone` | Confidential | receptionist | Only reception contacts patients about bookings. No clinical role needs it. |
| `appointment.patient_id` | Confidential | receptionist; doctor (own appointments); nurse (today's) | It ties a named person to a visit. The manager sees counts, never who attended. |
| `appointment.clinic_id` | Confidential | receptionist; doctor; nurse; manager (counts per clinic only) | Which clinic a person attends can reveal their condition (e.g. a cancer clinic) without any diagnosis. The manager's statistics count visits per clinic and are never joined to a patient. |
| `appointment.starts_at` | Confidential | receptionist; doctor (own); nurse (today's) | It says where a person will be and when, and with the clinic it hints at their condition. |
| `vital_signs.systolic_bp`, `diastolic_bp`, `heart_rate`, `temperature_c`, `weight_kg` | Restricted | the nurse who records them; the doctor of that appointment | Health data (special category under UK GDPR). Only the people treating the patient read it. Reception, manager and admin have no path to this table. |
| `diagnosis.description`, `diagnosis.notes` | Restricted | only the doctor of that appointment | The most sensitive data we hold. Not even the nurse reads it: the nurse's job needs the readings, not the diagnosis. |

## Design decisions

- **Clinical data is in its own two tables.** `vital_signs` and `diagnosis` point to `appointment`, but `appointment` holds no clinical data, so reception can be given full access to `patient` and `appointment` with no table, column or join that leads to a diagnosis. Hiding a column in the app would only hide it on screen; a separate table can be locked in the database.
- **Every clinical row records its author** (`recorded_by`, `recorded_at`), which protects integrity and lets Phase 3 allow only the author to change it.
- **Every foreign key is `ON DELETE RESTRICT`**, so deleting a patient or appointment cannot silently erase clinical history.
- **All staff are one `staff` table with a `role` column**, linked to their login by `user_id`. The ER model cannot force `appointment.doctor_id` to point at a doctor, so a Phase 3 trigger enforces it.
- **Staff who leave are set to `is_active = false`, not deleted**, so their name stays on the records they wrote while the security rules show them no data.
- The audit log is not a table yet; it is added in Phase 3 with triggers.
