import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/hospital_time.dart';

SupabaseClient get _db => Supabase.instance.client;

class Appointment {
  const Appointment({
    required this.id,
    required this.startsAt,
    required this.status,
    required this.version,
    required this.patientName,
    required this.clinicName,
    required this.doctorName,
  });

  final String id;
  final DateTime startsAt; // hospital (UK) time
  final String status; // booked, attended, cancelled or no_show
  final int version; // goes up by 1 on every change (0008)
  final String patientName;
  final String clinicName;
  final String doctorName;

  // An embedded row the caller may not read comes back as null, so every
  // name has a fallback instead of crashing.
  factory Appointment.fromRow(Map<String, dynamic> row) => Appointment(
    id: row['appointment_id'] as String,
    startsAt: toHospital(DateTime.parse(row['starts_at'] as String)),
    status: row['status'] as String,
    version: row['version'] as int,
    patientName: (row['patient'] as Map?)?['full_name'] as String? ?? '—',
    clinicName: (row['clinic'] as Map?)?['name'] as String? ?? '—',
    doctorName: (row['doctor'] as Map?)?['full_name'] as String? ?? '—',
  );
}

/// Today's appointments with patient, clinic and doctor names, joined by the
/// DATABASE in one request (not stitched together in Dart). RLS decides
/// which rows come back: a doctor gets only their own, a nurse and
/// reception get the whole day.
Future<List<Appointment>> fetchTodayAppointments() async {
  // "Today" is the HOSPITAL's day, the same one the database's RLS uses,
  // not the phone's (a phone in Cairo is 2 hours ahead).
  final now = hospitalNow();
  final start = hospitalDay(now.year, now.month, now.day);
  final end = hospitalDay(now.year, now.month, now.day + 1);
  final rows = await _db
      .from('appointment')
      .select(
        'appointment_id, starts_at, status, version, '
        'patient(full_name), clinic(name), '
        'doctor:staff!appointment_doctor_id_fkey(full_name)',
      )
      .gte('starts_at', start.toUtc().toIso8601String())
      .lt('starts_at', end.toUtc().toIso8601String())
      .order('starts_at', ascending: true);
  return rows.map(Appointment.fromRow).toList();
}

/// FR4: change an appointment's status, but only if it is still the version
/// we read. Throws PostgrestException: PT409 someone else changed it first,
/// 42501 not reception, 23505 the slot was taken again.
Future<void> updateAppointmentStatus(Appointment a, String status) => _db.rpc(
  'set_appointment_status',
  params: {
    'p_appointment_id': a.id,
    'p_status': status,
    'p_version': a.version,
  },
);

/// FR1: book. Throws PostgrestException if the database refuses it (double
/// booking, bad data or not allowed); see bookingErrorMessage.
Future<void> bookAppointment({
  required String patientId,
  required String doctorId,
  required String clinicId,
  required DateTime startsAt,
}) async {
  await _db.from('appointment').insert({
    'patient_id': patientId,
    'doctor_id': doctorId,
    'clinic_id': clinicId,
    'starts_at': startsAt.toUtc().toIso8601String(),
  });
}

/// FR7 (manager): counts per clinic from the clinic_appointment_stats view.
/// Numbers only, never patient names. Any other role gets zero rows.
Future<List<Map<String, dynamic>>> fetchClinicStats() => _db
    .from('clinic_appointment_stats')
    .select()
    .order('clinic_name', ascending: true);

/// One readable sentence for each way the database can refuse a write.
/// The codes are PostgreSQL's: 23505 unique, 23514 check, 23503 foreign key,
/// 42501 not allowed by RLS. PT409 is ours (0008): changed by someone else.
String dbErrorMessage(PostgrestException e, {required String duplicate}) {
  return switch (e.code) {
    '23505' => duplicate,
    '23514' => 'Some details are not valid. Please check and try again.',
    '23503' => 'Something you picked no longer exists. Please refresh.',
    '42501' => 'You are not allowed to do this.',
    'PT409' =>
      'Someone else changed this booking. Check the new status and try again.',
    _ => 'Could not save. Please try again.',
  };
}
