# 003 D5: encrypted diagnosis notes and masked patient view (0010)

- **Status:** SQL written and tested with `npm test`. Not run on live yet (Aly). Vault on our free project is not checked yet.
- **Goal:** the raw `diagnosis` table shows no readable notes, and the doctor still reads them in the app.
- **Check:** `npm test`, the 0010 part of `phase3.test.mjs`: ALL OK. If the doctor check is removed from `get_diagnoses`, 5 checks fail.
- **Before running 0010 on live:**
  1. Create the Vault secret `diagnosis_notes_key` in the dashboard with a long random value (`openssl rand -base64 32`). Keep a copy offline, in a different place from the backups.
  2. The audit trigger (0007) must accept an empty staff id. 0010 updates the saved diagnosis rows, and a migration has no login.
- **App change, at the same time as 0010:** `fetchDiagnoses` in `app/lib/clinical_data.dart`. Without it the notes are empty in the app. `saveDiagnosis` does not change. This code was not run here.

  ```dart
  Future<List<Map<String, dynamic>>> fetchDiagnoses(String appointmentId) async {
    final rows = await _db.rpc<List<dynamic>>(
      'get_diagnoses',
      params: {'p_appointment_id': appointmentId},
    );
    return rows.cast<Map<String, dynamic>>();
  }
  ```

- **Restore test (D7):** the secret of the old project cannot be read in a new project. Create it again there with the same value, or the notes cannot be read. `seed.sql` also needs the secret, because it saves one note.
- **Notes:** backups made before 0010 still have the plain notes. No screen uses `patient_masked` yet.
