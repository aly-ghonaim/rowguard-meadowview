import 'package:flutter/material.dart';

/// Shown only while Supabase reads the saved session (usually a moment).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_hospital_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text('RowGuard', style: theme.textTheme.headlineMedium),
            Text('Meadowview Outpatients', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              semanticsLabel: 'Checking your session',
            ),
            const SizedBox(height: 12),
            const Text('Checking your session…'),
          ],
        ),
      ),
    );
  }
}
