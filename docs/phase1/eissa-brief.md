   # RowGuard Phase 1: Eissa's brief (use-case diagram, class diagram, wireframes)

   **Status: DRAFT, assuming our department is Outpatient Appointments.** The department email arrives Wed 25 Nov. If it changes, Aly will tell you straight away. Start now anyway: most of this will not change.

   **Send your finished work to Aly by Thu 26 Nov, 22:00.** Aly audits it on Friday morning, and Marwan builds the PDF at 16:00, so there is no slack after Thursday.

   ## 1. What you must produce (3 marks)

   1. **Use-case diagram.** The actors are the app users (the 5 roles below). The use cases are the things they do in the app (section 4).
   2. **Class diagram.** One class per database table (section 3), with attributes and links between classes.
   3. **4 to 6 wireframes** of key screens. Hand sketches are fine. **Every wireframe must be labelled with:**
      - the **role** that uses it, and
      - the **tables** it reads and writes.

      The marker checks for these labels. Without them you lose marks.

   ## 2. The 5 roles (use these exact names, lowercase)

   `receptionist`, `doctor`, `nurse`, `manager`, `admin`

   Use the same names in the use-case actors, the wireframe labels and the class diagram. Do not write "clinician", "staff" or "Receptionist" with a capital letter.

   | Role | Can see | Can change | Can never see |
   |---|---|---|---|
   | receptionist | Patient details, appointments | Patients, appointments | Diagnoses, vital signs |
   | doctor | Own patients' full records | Own diagnoses and notes | Other doctors' patients |
   | nurse | Today's appointments, vital signs | Vital signs | Diagnoses, notes |
   | manager | Appointment numbers, clinics | Clinic details | Patient names, diagnoses |
   | admin | Staff list | Staff and roles | All patient health data |

   ## 3. The tables (source for the class diagram)

   6 tables. Use these exact names. Types are shown so you can copy them. **Sensitivity** is how secret the data is: Public, Internal, Confidential, Restricted (health data).

   **clinic**
   - clinic_id (uuid, key)
   - name (text)
   - room (text)
   - opening_hours (text)

   **staff**
   - staff_id (uuid, key)
   - user_id (uuid): links to the login
   - full_name (text)
   - role (text): one of the 5 roles
   - is_active (boolean): false = left or suspended

   **patient**
   - patient_id (uuid, key)
   - nhs_number (text): 10 digits, unique
   - full_name (text)
   - date_of_birth (date)
   - phone (text, optional)

   **appointment**
   - appointment_id (uuid, key)
   - patient_id (uuid) → patient
   - doctor_id (uuid) → staff (must be a doctor)
   - clinic_id (uuid) → clinic
   - starts_at (timestamp)
   - status (text): booked / attended / cancelled / no_show

   **vital_signs** (Restricted)
   - vital_signs_id (uuid, key)
   - appointment_id (uuid) → appointment
   - recorded_by (uuid) → staff (the nurse)
   - recorded_at (timestamp)
   - systolic_bp, diastolic_bp, heart_rate (int)
   - temperature_c, weight_kg (decimal)

   **diagnosis** (Restricted)
   - diagnosis_id (uuid, key)
   - appointment_id (uuid) → appointment
   - recorded_by (uuid) → staff (the doctor)
   - recorded_at (timestamp)
   - description (text)
   - notes (text, optional)

   **Links between classes** (1 = exactly one, 0..* = zero or many):

   | From | To | Meaning |
   |---|---|---|
   | patient 1 | appointment 0..* | a patient has many appointments |
   | staff (doctor) 1 | appointment 0..* | a doctor has many appointments |
   | clinic 1 | appointment 0..* | a clinic holds many appointments |
   | appointment 1 | vital_signs 0..* | an appointment can have readings |
   | appointment 1 | diagnosis 0..* | an appointment can have a diagnosis |
   | staff 1 | vital_signs 0..* | a nurse records many readings |
   | staff 1 | diagnosis 0..* | a doctor records many diagnoses |

   **Rules for the class diagram**
   - Do **not** add classes that are not tables (no "User", "Admin" or "Login" class). The ER model is the single source of truth.
   - Keep the **diagnosis** and **vital_signs** classes visibly separate from appointment. That separation is the main security design: the receptionist can manage bookings with no path to a diagnosis.

   ## 4. Use cases (from Badrawy's requirements, FR1 to FR8)

   | ID | Actor | Use case |
   |---|---|---|
   | FR1 | receptionist | Book an appointment (the same doctor can't be booked twice at the same time) |
   | FR2 | doctor | See own appointments for today |
   | FR3 | receptionist | Add a new patient (NHS number must be 10 digits and unique) |
   | FR4 | receptionist | Mark an appointment attended, cancelled or no-show |
   | FR5 | nurse | Record vital signs |
   | FR6 | doctor | Record a diagnosis for own appointment |
   | FR7 | manager | See appointment numbers per clinic (no patient names) |
   | FR8 | admin | Add staff with one of the 5 roles |

   Everyone must also **sign in** first. You can show it as a shared "Sign in" use case that the other use cases include.

   ## 5. Suggested wireframes (pick 4 to 6; I suggest all 6)

   | # | Screen | Role | Reads | Writes |
   |---|---|---|---|---|
   | 1 | Sign in | all 5 roles | staff (role, is_active) | nothing |
   | 2 | Book appointment | receptionist | patient, staff (doctors only), clinic | appointment |
   | 3 | Today's appointments | doctor (own only), nurse | appointment, patient (name only) | nothing |
   | 4 | Record vital signs | nurse | appointment, patient (name only) | vital_signs |
   | 5 | Write diagnosis | doctor | appointment, patient, vital_signs | diagnosis |
   | 6 | Clinic statistics | manager | appointment, clinic (counts only) | nothing |

   If you want the admin represented, swap out screen 1 or 6 for an "Add staff" screen (admin, reads and writes staff).

   **What each wireframe should show**
   - The role and the tables, written clearly on the sketch (for example: `Role: nurse. Reads: appointment, patient. Writes: vital_signs`).
   - Input fields with their rules where they matter, e.g. on a new patient: "NHS number: 10 digits".
   - Error states, e.g. a "slot already booked" message on screen 2.
   - **Screen 3 for the nurse must not show any diagnosis**, and **screen 2 and 3 for the receptionist must not show any diagnosis or vital signs**. A wireframe that shows forbidden data contradicts our own requirements.
   - Screen 6 (manager) shows numbers only, with no patient names.

   ## 6. Tools

   - Diagrams: draw.io (free). Use-case and class diagrams have ready-made shapes.
   - Wireframes: hand sketches are accepted. A clear phone photo or a draw.io/Figma frame is fine.

   ## 7. What to send back

   Send these to Aly by **Thu 26 Nov, 22:00**:
   1. Use-case diagram (PNG or PDF)
   2. Class diagram (PNG or PDF)
   3. Wireframes (PNG or PDF), with the role and table labels on each

   If a name here looks wrong, or you are unsure what a table means, ask Aly before you draw it. Do not invent new table or role names.
