import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rowguard/idle_sign_out.dart';

void main() {
  late int signOuts;
  late DateTime fakeNow;

  Widget app() => MaterialApp(
    home: IdleSignOut(
      now: () => fakeNow,
      onIdle: () => signOuts++,
      child: const Scaffold(body: Center(child: Text('screen'))),
    ),
  );

  setUp(() {
    signOuts = 0;
    fakeNow = DateTime(2026, 12, 22, 9);
  });

  testWidgets('signs out after 5 minutes without a touch', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(minutes: 4, seconds: 59));
    expect(signOuts, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(signOuts, 1);
  });

  testWidgets('a touch restarts the 5 minutes', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(minutes: 4));
    await tester.tap(find.text('screen'));
    await tester.pump(const Duration(minutes: 4));
    expect(signOuts, 0);
    await tester.pump(const Duration(minutes: 1));
    expect(signOuts, 1);
  });

  testWidgets('phone locked for 6 minutes: signed out on return', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    // While the phone sleeps the timer does not run; only the clock moves.
    fakeNow = fakeNow.add(const Duration(minutes: 6));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(signOuts, 1);
    await tester.pumpWidget(const SizedBox()); // dispose: cancels the timer
  });

  testWidgets('a 2-minute break does not sign out', (tester) async {
    await tester.pumpWidget(app());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    fakeNow = fakeNow.add(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(signOuts, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
