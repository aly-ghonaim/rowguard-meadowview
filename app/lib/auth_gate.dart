import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/main.dart';
import 'package:rowguard/screens/home_screen.dart';
import 'package:rowguard/screens/login_screen.dart';
import 'package:rowguard/screens/splash_screen.dart';

/// Decides which screen to show from the REAL auth state, not a timer:
/// - no event yet  -> Splash (Supabase is reading the saved session)
/// - no session    -> Login
/// - session       -> Home
/// Routing lives here, in the auth listener, so after sign-out the back
/// button can never return to a screen that needs a login.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final StreamSubscription<AuthState> _signOutWatcher;

  @override
  void initState() {
    super.initState();
    _signOutWatcher = Supabase.instance.client.auth.onAuthStateChange.listen((
      state,
    ) {
      if (state.event == AuthChangeEvent.signedOut) {
        // Remove every screen pushed on top of Home, so none stays reachable.
        navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  void dispose() {
    _signOutWatcher.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SplashScreen();
        return snapshot.data?.session == null
            ? const LoginScreen()
            : const HomeScreen();
      },
    );
  }
}
