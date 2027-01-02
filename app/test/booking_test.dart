import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/booking_data.dart';
import 'package:rowguard/clinic_colors.dart';
import 'package:rowguard/hospital_time.dart';
import 'package:rowguard/validators.dart';

void main() {
  setUpAll(initHospitalTime);

  group('patient validators match the database CHECKs', () {
    test('NHS number must be exactly 10 digits', () {
      expect(validateNhsNumber('12345'), isNotNull);
      expect(validateNhsNumber('12345abcde'), isNotNull);
      expect(validateNhsNumber('9990000099'), isNull);
    });
    test('name cannot be blank', () {
      expect(validateFullName('   '), isNotNull);
      expect(validateFullName('Test Patient 99'), isNull);
    });
    test('phone is optional but must look like a phone', () {
      expect(validatePhone(''), isNull);
      expect(validatePhone('abc'), isNotNull);
      expect(validatePhone('+44 7000 000000'), isNull);
    });
  });

  group('dbErrorMessage turns database refusals into one sentence', () {
    PostgrestException err(String code) =>
        PostgrestException(message: 'raw', code: code);
    test('double booking', () {
      expect(dbErrorMessage(err('23505'), duplicate: 'Taken.'), 'Taken.');
    });
    test('not allowed by RLS', () {
      expect(
        dbErrorMessage(err('42501'), duplicate: 'x'),
        'You are not allowed to do this.',
      );
    });
    test('a booking changed by someone else asks for a second look', () {
      expect(
        dbErrorMessage(err('PT409'), duplicate: 'x'),
        contains('Someone else changed this booking'),
      );
    });
    test('unknown code never shows the raw message', () {
      expect(
        dbErrorMessage(err('XX000'), duplicate: 'x'),
        isNot(contains('raw')),
      );
    });
  });

  group('Appointment.fromRow', () {
    test('reads a joined row', () {
      final a = Appointment.fromRow({
        'appointment_id': 'a1',
        'starts_at': '2030-01-07T10:00:00+00:00',
        'status': 'booked',
        'version': 3,
        'patient': {'full_name': 'Test Patient 01'},
        'clinic': {'name': 'Cardiology Clinic'},
        'doctor': {'full_name': 'Test Doctor 01'},
      });
      expect(a.patientName, 'Test Patient 01');
      expect(a.clinicName, 'Cardiology Clinic');
      expect(a.doctorName, 'Test Doctor 01');
      expect(a.version, 3);
    });
    test('a hidden joined row (refused by RLS) does not crash', () {
      final a = Appointment.fromRow({
        'appointment_id': 'a1',
        'starts_at': '2030-01-07T10:00:00+00:00',
        'status': 'booked',
        'version': 3,
        'patient': null,
        'clinic': null,
        'doctor': null,
      });
      expect(a.doctorName, '—');
    });
  });

  group('hospital time and the 12-hour clock', () {
    test('12-hour format', () {
      expect(time12(DateTime(2030, 1, 1, 0, 0)), '12:00 AM');
      expect(time12(DateTime(2030, 1, 1, 12, 30)), '12:30 PM');
      expect(time12(DateTime(2030, 1, 1, 16, 0)), '4:00 PM');
      expect(time12FromSql('22:00:00'), '10:00 PM');
    });
    test('UTC from the database is shown in UK time, summer and winter', () {
      // January: UK time = UTC. July: UK summer time = UTC + 1.
      expect(time12(toHospital(DateTime.utc(2030, 1, 7, 16))), '4:00 PM');
      expect(time12(toHospital(DateTime.utc(2030, 7, 8, 15))), '4:00 PM');
    });
    test('a hospital day runs from UK midnight to UK midnight', () {
      final start = hospitalDay(2030, 7, 8);
      final end = hospitalDay(2030, 7, 8 + 1);
      expect(start.toUtc(), DateTime.utc(2030, 7, 7, 23));
      expect(end.difference(start), const Duration(hours: 24));
      expect(hospitalDay(2030, 12, 32), hospitalDay(2031, 1, 1));
    });
    test('fromRow converts starts_at to UK time', () {
      final a = Appointment.fromRow({
        'appointment_id': 'a1',
        'starts_at': '2030-07-08T15:00:00+00:00',
        'status': 'booked',
        'version': 3,
      });
      expect(time12(a.startsAt), '4:00 PM');
    });
  });

  group('booking choices', () {
    const mon = (weekday: 1, starts: '16:00:00', ends: '22:00:00');
    const wed = (weekday: 3, starts: '16:00:00', ends: '22:00:00');
    const sat = (weekday: 6, starts: '09:00:00', ends: '12:30:00');

    test('schedule summary groups days by their hours', () {
      expect(scheduleSummary([wed, mon]), 'Mon, Wed · 4:00 PM–10:00 PM');
      expect(
        scheduleSummary([mon, sat]),
        'Mon · 4:00 PM–10:00 PM; Sat · 9:00 AM–12:30 PM',
      );
    });
    test("only the doctor's weekdays in the next two weeks", () {
      // 7 Jan 2030 is a Monday.
      final days = workingDays({1, 3}, DateTime(2030, 1, 7));
      expect(days.map(sqlDate), [
        '2030-01-07',
        '2030-01-09',
        '2030-01-14',
        '2030-01-16',
      ]);
    });
    test('no sessions means no days', () {
      expect(workingDays({}, DateTime(2030, 1, 7)), isEmpty);
    });
  });

  test('each seeded clinic gets its own, stable colour', () {
    final colours = {
      for (final c in [
        'Cardiology Clinic',
        'Dermatology Clinic',
        'Diabetes Clinic',
      ])
        clinicColor(c),
    };
    expect(colours.length, 3);
    expect(clinicColor('Cardiology Clinic'), clinicColor('Cardiology Clinic'));
  });
}
