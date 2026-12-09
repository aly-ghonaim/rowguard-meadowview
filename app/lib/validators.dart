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
