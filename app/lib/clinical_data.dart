import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get _db => Supabase.instance.client;

// Restricted health data (vital signs, diagnosis). Who may read or write
// is decided by RLS in the database, not by this file:
//   vital signs: the nurse (today's appointments) and that appointment's doctor
//   diagnosis:   only that appointment's doctor
// recorded_by is never sent: the database fills it from the login, so
// nobody can save under a colleague's name.

/// FR5: readings for one appointment, oldest first.
Future<List<Map<String, dynamic>>> fetchVitals(String appointmentId) => _db
    .from('vital_signs')
    .select(
      'recorded_at, systolic_bp, diastolic_bp, heart_rate, temperature_c, '
      'weight_kg, nurse:staff!vital_signs_recorded_by_fkey(full_name)',
    )
    .eq('appointment_id', appointmentId)
    .order('recorded_at', ascending: true);

/// FR5 (nurse): save one set of readings. Empty fields are sent as null.
/// Throws PostgrestException: 23514 bad reading, 42501 not allowed.
Future<void> saveVitals({
  required String appointmentId,
  int? systolic,
  int? diastolic,
  int? heartRate,
  double? temperature,
  double? weight,
}) => _db.from('vital_signs').insert({
  'appointment_id': appointmentId,
  'systolic_bp': systolic,
  'diastolic_bp': diastolic,
  'heart_rate': heartRate,
  'temperature_c': temperature,
  'weight_kg': weight,
});

/// FR6 (doctor): diagnoses for one of the doctor's own appointments, oldest
/// first. Since 0010 the notes are encrypted in the table; only get_diagnoses
/// decrypts them, after checking the caller is this appointment's doctor.
Future<List<Map<String, dynamic>>> fetchDiagnoses(String appointmentId) async =>
    List<Map<String, dynamic>>.from(
      await _db.rpc(
        'get_diagnoses',
        params: {'p_appointment_id': appointmentId},
      ),
    );

/// FR6 (doctor): write a diagnosis. Throws 42501 if it is not their patient.
Future<void> saveDiagnosis({
  required String appointmentId,
  required String description,
  String? notes,
}) => _db.from('diagnosis').insert({
  'appointment_id': appointmentId,
  'description': description.trim(),
  'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
});

/// "BP 120/80 · HR 72 · 36.8 °C · 70.5 kg", only the readings taken.
String vitalsSummary(Map<String, dynamic> row) => [
  if (row['systolic_bp'] != null)
    'BP ${row['systolic_bp']}/${row['diastolic_bp']}',
  if (row['heart_rate'] != null) 'HR ${row['heart_rate']}',
  if (row['temperature_c'] != null)
    '${(row['temperature_c'] as num).toStringAsFixed(1)} °C',
  if (row['weight_kg'] != null)
    '${(row['weight_kg'] as num).toStringAsFixed(1)} kg',
].join(' · ');
