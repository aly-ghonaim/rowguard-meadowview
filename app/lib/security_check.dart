import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/booking_data.dart';
import 'package:rowguard/clinical_data.dart';

// D6: show that the DATABASE refuses what a role may not do. The app normally
// hides these actions, so this button sends one on purpose.
//
// The values can never be saved: no appointment has the all-zero ID, and an
// NHS number must be 10 digits. If an access rule were missing, the foreign
// key or the CHECK would still stop the row, with a different error code.

const _noAppointment = '00000000-0000-0000-0000-000000000000';

/// One action this role is not allowed to do: its name, and the request.
(String, Future<void> Function()) forbiddenAction(String role) =>
    switch (role) {
      'receptionist' || 'nurse' => (
        'add a diagnosis',
        () => saveDiagnosis(
          appointmentId: _noAppointment,
          description: 'Security check',
        ),
      ),
      // Doctor, manager and admin: only reception may add a patient.
      _ => (
        'add a patient',
        () => addPatient(
          nhsNumber: '0',
          fullName: 'Security check',
          dateOfBirth: DateTime(2000),
        ),
      ),
    };

/// Runs [request]. Returns the database's own message if it was refused with
/// 42501 (insufficient_privilege), or null for any other result: saved,
/// another error code, or no connection.
Future<String?> refusalMessage(Future<void> Function() request) async {
  try {
    await request();
    return null;
  } on PostgrestException catch (e) {
    return e.code == '42501' ? e.message : null;
  } catch (_) {
    return null;
  }
}

/// The button on Home. Tests pass their own [request]; the app never does.
class SecurityCheckButton extends StatefulWidget {
  const SecurityCheckButton(this.role, {super.key, this.request});
  final String role;
  final Future<void> Function()? request;

  @override
  State<SecurityCheckButton> createState() => _SecurityCheckButtonState();
}

class _SecurityCheckButtonState extends State<SecurityCheckButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final (action, request) = forbiddenAction(widget.role);
    final message = await refusalMessage(widget.request ?? request);
    if (!mounted) return;
    setState(() => _busy = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          message == null ? 'Check failed' : 'Refused by the database',
        ),
        content: Text(
          'Tried to $action as ${widget.role}.'
          '${message == null ? '' : '\n\n$message'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _busy ? null : _run,
    icon: const Icon(Icons.shield_outlined),
    label: const Text('Security check'),
  );
}
