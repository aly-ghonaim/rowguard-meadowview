import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/auth_gate.dart';
import 'package:rowguard/config.dart';
import 'package:rowguard/hospital_time.dart';
import 'package:rowguard/idle_sign_out.dart';

/// Lets the auth gate clear every screen off the stack when the user signs out.
final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initHospitalTime();

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    runApp(
      const _ConfigErrorApp(
        'Missing Supabase settings. Run with --dart-define-from-file=.env',
      ),
    );
    return;
  }
  if (looksLikeSecretKey(supabaseAnonKey)) {
    runApp(
      const _ConfigErrorApp(
        'This is the SECRET key. The app only accepts the anon (public) key.',
      ),
    );
    return;
  }

  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
  runApp(const RowGuardApp());
}

class RowGuardApp extends StatelessWidget {
  const RowGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RowGuard',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F4E79),
        useMaterial3: true,
      ),
      home: const AuthGate(),
      // Above every screen and dialog, so any touch anywhere counts.
      builder: (context, child) =>
          IdleSignOut(onIdle: _signOutIfSignedIn, child: child!),
    );
  }
}

/// SR9. signOut clears the session on the phone BEFORE it calls the server,
/// so this works offline; a failed server call is ignored on purpose.
void _signOutIfSignedIn() {
  final auth = Supabase.instance.client.auth;
  if (auth.currentSession != null) auth.signOut().ignore();
}

class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
