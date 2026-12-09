import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

// Form checks are for usability only. The database is the security boundary.

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your work email.';
  if (!_emailPattern.hasMatch(email)) {
    return 'Enter a valid email, like name@hospital.test.';
  }
  return null;
}

String? validatePassword(String? value) =>
    (value == null || value.isEmpty) ? 'Enter your password.' : null;

// The same rules as the database CHECKs (patient table), so the user hears
// about a mistake before the database refuses it.
String? validateNhsNumber(String? value) =>
    RegExp(r'^\d{10}$').hasMatch(value?.trim() ?? '')
    ? null
    : 'NHS number must be exactly 10 digits.';

String? validateFullName(String? value) =>
    (value?.trim() ?? '').isEmpty ? 'Enter the full name.' : null;

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return null; // optional
  return RegExp(r'^[+]?[0-9 ]{7,20}$').hasMatch(phone)
      ? null
      : 'Phone: digits and spaces only, 7 to 20.';
}

/// One readable sentence for a failed sign-in. The raw error is never shown:
/// it can leak details and means nothing to a receptionist.
String loginErrorMessage(Object error) {
  if (error is SocketException || error is AuthRetryableFetchException) {
    return 'No connection. Check your internet and try again.';
  }
  if (error is AuthException) {
    if (error.code == 'invalid_credentials' || error.statusCode == '400') {
      return 'Wrong email or password.';
    }
    if (error.code == 'email_not_confirmed') {
      return 'This account is not active yet. Ask your admin.';
    }
  }
  return 'Sign-in failed. Please try again.';
}
