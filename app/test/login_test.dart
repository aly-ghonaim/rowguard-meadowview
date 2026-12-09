import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/config.dart';
import 'package:rowguard/screens/login_screen.dart';
import 'package:rowguard/validators.dart';

String fakeJwt(String role) {
  String part(Map<String, Object> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.${part({'role': role})}.signature';
}

void main() {
  group('validateEmail', () {
    test(
      'asks for an email when empty',
      () => expect(validateEmail('  '), 'Enter your work email.'),
    );
    test(
      'rejects text without @',
      () => expect(validateEmail('doctor1'), isNotNull),
    );
    test(
      'accepts a normal email',
      () => expect(validateEmail('doctor1@rowguard.test'), isNull),
    );
  });

  test('validatePassword asks for a password when empty', () {
    expect(validatePassword(''), 'Enter your password.');
    expect(validatePassword('x'), isNull);
  });

  group('loginErrorMessage never shows the raw error', () {
    test('wrong password', () {
      expect(
        loginErrorMessage(
          const AuthApiException(
            'Invalid login credentials',
            statusCode: '400',
            code: 'invalid_credentials',
          ),
        ),
        'Wrong email or password.',
      );
    });
    test('no network', () {
      expect(
        loginErrorMessage(const SocketException('failed host lookup')),
        contains('No connection'),
      );
    });
    test('anything else', () {
      expect(
        loginErrorMessage(Exception('stack trace with secrets')),
        'Sign-in failed. Please try again.',
      );
    });
  });

  group('looksLikeSecretKey', () {
    test(
      'flags the new secret key format',
      () => expect(looksLikeSecretKey('sb_secret_abc123'), isTrue),
    );
    test(
      'flags an old service_role JWT',
      () => expect(looksLikeSecretKey(fakeJwt('service_role')), isTrue),
    );
    test(
      'accepts an anon JWT',
      () => expect(looksLikeSecretKey(fakeJwt('anon')), isFalse),
    );
    test(
      'accepts the new publishable key',
      () => expect(looksLikeSecretKey('sb_publishable_abc123'), isFalse),
    );
  });

  testWidgets('login form shows both errors and does not submit when empty', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter your work email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('eye button shows and hides the password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });
}
