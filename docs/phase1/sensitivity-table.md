# §3 Attribute sensitivity (generated from er-model.dbml)

| Table | Column | Type | Sensitivity | Note |
|---|---|---|---|---|
| clinic | clinic_id | uuid | Internal |  |
| clinic | name | text | Public |  |
| clinic | room | text | Internal |  |
| clinic | opening_hours | text | Public |  |
| staff | staff_id | uuid | Internal |  |
| staff | user_id | uuid | Internal | Links to the Supabase Auth login (auth.users.id) |
| staff | full_name | text | Internal |  |
| staff | role | text | Internal | One of: receptionist, doctor, nurse, manager, admin |
| staff | is_active | boolean | Internal | false = left or suspended; RLS shows them no data |
| patient | patient_id | uuid | Internal |  |
| patient | nhs_number | text | Confidential | Fake 10-digit number only |
| patient | full_name | text | Confidential |  |
| patient | date_of_birth | date | Confidential |  |
| patient | phone | text | Confidential |  |
| appointment | appointment_id | uuid | Internal |  |
| appointment | patient_id | uuid | Confidential | Who is attending |
| appointment | doctor_id | uuid | Internal | Must be a staff row with role doctor |
| appointment | clinic_id | uuid | Confidential | Which clinic a patient attends can reveal their condition |
| appointment | starts_at | timestamptz | Confidential |  |
| appointment | status | text | Internal | booked / attended / cancelled / no_show |
| vital_signs | vital_signs_id | uuid | Internal |  |
| vital_signs | appointment_id | uuid | Internal |  |
| vital_signs | recorded_by | uuid | Internal | The nurse who took the readings |
| vital_signs | recorded_at | timestamptz | Internal |  |
| vital_signs | systolic_bp | int | Restricted |  |
| vital_signs | diastolic_bp | int | Restricted |  |
| vital_signs | heart_rate | int | Restricted |  |
| vital_signs | temperature_c | numeric(3,1) | Restricted |  |
| vital_signs | weight_kg | numeric(5,1) | Restricted |  |
| diagnosis | diagnosis_id | uuid | Internal |  |
| diagnosis | appointment_id | uuid | Internal |  |
| diagnosis | recorded_by | uuid | Internal | The doctor who made the diagnosis |
| diagnosis | recorded_at | timestamptz | Internal |  |
| diagnosis | description | text | Restricted |  |
| diagnosis | notes | text | Restricted |  |
