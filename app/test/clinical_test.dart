import 'package:flutter_test/flutter_test.dart';

import 'package:rowguard/clinical_data.dart';
import 'package:rowguard/validators.dart';

// The form rules must match the vital_signs CHECKs in 0001, so the nurse
// hears about a mistake before the database refuses it.
void main() {
  group('one reading', () {
    test('blank means not measured', () {
      expect(validateReading('', 40, 300), isNull);
      expect(validateReading('  ', 40, 300), isNull);
    });
    test('range edges match the CHECK (between is inclusive)', () {
      expect(validateReading('40', 40, 300), isNull);
      expect(validateReading('300', 40, 300), isNull);
      expect(validateReading('39', 40, 300), isNotNull);
      expect(validateReading('301', 40, 300), isNotNull);
    });
    test('text and decimals are refused where the column is int', () {
      expect(validateReading('abc', 40, 300), 'Numbers only.');
      expect(validateReading('120.5', 40, 300, whole: true), isNotNull);
      expect(validateReading('36.8', 25, 45), isNull);
    });
  });

  group('readings together', () {
    test('at least one reading (has_reading CHECK)', () {
      expect(validateVitalsTogether(), 'Enter at least one reading.');
      expect(validateVitalsTogether(heartRate: 72), isNull);
    });
    test('blood pressure needs both numbers (bp_pair CHECK)', () {
      expect(validateVitalsTogether(systolic: 120), isNotNull);
      expect(validateVitalsTogether(diastolic: 80), isNotNull);
      expect(validateVitalsTogether(systolic: 120, diastolic: 80), isNull);
    });
    test('diastolic below systolic (bp_order CHECK)', () {
      expect(validateVitalsTogether(systolic: 80, diastolic: 80), isNotNull);
      expect(validateVitalsTogether(systolic: 80, diastolic: 120), isNotNull);
    });
  });

  test('vitals summary shows only what was measured', () {
    expect(
      vitalsSummary({
        'systolic_bp': 120,
        'diastolic_bp': 80,
        'heart_rate': 72,
        'temperature_c': 36.8,
        'weight_kg': 70,
      }),
      'BP 120/80 · HR 72 · 36.8 °C · 70.0 kg',
    );
    expect(vitalsSummary({'heart_rate': 60}), 'HR 60');
  });
}
