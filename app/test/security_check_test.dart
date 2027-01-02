import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/security_check.dart';

// D6: only error code 42501 counts as "refused by the database".
void main() {
  const rlsMessage =
      'new row violates row-level security policy for table "diagnosis"';

  Future<void> tapCheck(
    WidgetTester tester,
    Future<void> Function() request,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SecurityCheckButton('nurse', request: request)),
      ),
    );
    await tester.tap(find.text('Security check'));
    await tester.pumpAndSettle();
  }

  testWidgets('42501 shows the refusal and the real message', (tester) async {
    await tapCheck(
      tester,
      () async =>
          throw const PostgrestException(message: rlsMessage, code: '42501'),
    );
    expect(find.text('Refused by the database'), findsOneWidget);
    expect(find.textContaining(rlsMessage), findsOneWidget);
    expect(find.text('Check failed'), findsNothing);
  });

  final others = <String, Future<void> Function()>{
    'another database error (23514)': () async =>
        throw const PostgrestException(message: 'raw', code: '23514'),
    'no connection': () async => throw Exception('raw'),
    'a request that was not refused': () async {},
  };
  for (final MapEntry(key: name, value: request) in others.entries) {
    testWidgets('$name shows Check failed', (tester) async {
      await tapCheck(tester, request);
      expect(find.text('Check failed'), findsOneWidget);
      expect(find.text('Refused by the database'), findsNothing);
      expect(find.textContaining('raw'), findsNothing);
    });
  }

  test('each role tries something it may not do', () {
    for (final role in ['receptionist', 'nurse']) {
      expect(forbiddenAction(role).$1, 'add a diagnosis');
    }
    for (final role in ['doctor', 'manager', 'admin']) {
      expect(forbiddenAction(role).$1, 'add a patient');
    }
  });
}
