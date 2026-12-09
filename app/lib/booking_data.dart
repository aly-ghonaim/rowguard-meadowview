import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/hospital_time.dart';

SupabaseClient get _db => Supabase.instance.client;

/// A name + id pair for pickers (patients, doctors, clinics).
class Option {
  const Option(this.id, this.label);
  final String id;
  final String label;
}

/// Patient search, done by the DATABASE (not by filtering a list in the app).
/// 10 digits = exact NHS number; anything else = part of the name.
/// The search text is sent as a value, never pasted into the query.
Future<List<Option>> searchPatients(String text) async {
  final q = text.trim();
  if (q.isEmpty) return const [];
  final base = _db.from('patient').select('patient_id, full_name, nhs_number');
  final rows = RegExp(r'^\d{10}$').hasMatch(q)
      ? await base.eq('nhs_number', q).limit(20)
      : await base
            .ilike('full_name', '%$q%')
            .order('full_name', ascending: true)
            .limit(20);
  return [
    for (final r in rows)
      Option(
        r['patient_id'] as String,
        '${r['full_name']} · NHS ${r['nhs_number']}',
      ),
  ];
}

/// Clinics, shown as "Cardiology · Room 1.04".
Future<List<Option>> fetchClinics() async {
  final rows = await _db
      .from('clinic')
      .select('clinic_id, name, room')
      .order('name', ascending: true);
  return [
    for (final r in rows)
      Option(r['clinic_id'] as String, '${r['name']} · ${r['room']}'),
  ];
}

/// One weekly session: a doctor works at a clinic on [weekday] (1 = Mon,
/// 7 = Sun) from [starts] to [ends], as database times like "16:00:00".
typedef Session = ({int weekday, String starts, String ends});

/// A doctor who works at the chosen clinic, with their weekly sessions there.
class ClinicDoctor {
  const ClinicDoctor(this.id, this.name, this.sessions);
  final String id;
  final String name;
  final List<Session> sessions;

  /// "Mon, Wed, Sat · 4:00 PM–10:00 PM". Two doctors with the same name
  /// are told apart by their days.
  String get schedule => scheduleSummary(sessions);

  Set<int> get weekdays => {for (final s in sessions) s.weekday};
}

/// Days grouped by their hours, e.g. "Mon, Wed · 4:00 PM–10:00 PM".
String scheduleSummary(List<Session> sessions) {
  final byHours = <String, List<int>>{};
  for (final s in sessions) {
    final hours = '${time12FromSql(s.starts)}–${time12FromSql(s.ends)}';
    byHours.putIfAbsent(hours, () => []).add(s.weekday);
  }
  return [
    for (final e in byHours.entries)
      '${(e.value..sort()).map(weekdayShort).join(', ')} · ${e.key}',
  ].join('; ');
}

/// FR1: the doctors who work at [clinicId], from the clinic_session table,
/// with names joined by the database. Grouped here because one doctor has
/// several sessions.
Future<List<ClinicDoctor>> fetchClinicDoctors(String clinicId) async {
  final rows = await _db
      .from('clinic_session')
      .select(
        'doctor_id, weekday, starts, ends, '
        'doctor:staff!clinic_session_doctor_id_fkey(full_name)',
      )
      .eq('clinic_id', clinicId)
      .order('weekday', ascending: true);
  final names = <String, String>{};
  final sessions = <String, List<Session>>{};
  for (final r in rows) {
    final id = r['doctor_id'] as String;
    names[id] = (r['doctor'] as Map?)?['full_name'] as String? ?? '—';
    sessions.putIfAbsent(id, () => []).add((
      weekday: r['weekday'] as int,
      starts: r['starts'] as String,
      ends: r['ends'] as String,
    ));
  }
  return [
    for (final id in sessions.keys) ClinicDoctor(id, names[id]!, sessions[id]!),
  ]..sort((a, b) => a.name.compareTo(b.name));
}

/// The days in the next two weeks (from today, hospital time) on which the
/// doctor works at this clinic.
// UTC dates so the phone's own daylight-saving rules cannot shift a day.
List<DateTime> workingDays(Set<int> weekdays, DateTime today) => [
  for (var i = 0; i < 14; i++)
    DateTime.utc(today.year, today.month, today.day + i),
].where((d) => weekdays.contains(d.weekday)).toList();

/// Free 30-minute start times for that doctor, clinic and day, worked out
/// by the database function available_slots (already booked and past times
/// are left out). Parameters are sent as values, never as SQL text.
Future<List<DateTime>> fetchFreeSlots({
  required String clinicId,
  required String doctorId,
  required DateTime day,
}) async {
  final rows = await _db.rpc<List<dynamic>>(
    'available_slots',
    params: {
      'p_clinic_id': clinicId,
      'p_doctor_id': doctorId,
      'p_day': sqlDate(day),
    },
  );
  return [
    for (final r in rows)
      toHospital(DateTime.parse((r as Map)['slot_start'] as String)),
  ];
}

/// FR3: register a patient. Returns the new patient as an Option.
/// Throws PostgrestException 23505 if the NHS number already exists.
Future<Option> addPatient({
  required String nhsNumber,
  required String fullName,
  required DateTime dateOfBirth,
  String? phone,
}) async {
  final row = await _db
      .from('patient')
      .insert({
        'nhs_number': nhsNumber,
        'full_name': fullName,
        'date_of_birth': dateOfBirth.toIso8601String().substring(0, 10),
        'phone': (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
      })
      .select('patient_id, full_name, nhs_number')
      .single();
  return Option(
    row['patient_id'] as String,
    '${row['full_name']} · NHS ${row['nhs_number']}',
  );
}
