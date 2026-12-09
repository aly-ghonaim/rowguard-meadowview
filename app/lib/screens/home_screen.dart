import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/staff.dart';

/// Home: greets the user by name and role, from their own staff row.
/// The screens for each role are added next; for now they are listed only.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<StaffMember?> _staff = fetchCurrentStaff();

  // The screens each role will get (from the Phase 1 wireframes).
  static const _screensByRole = {
    'receptionist': ['Book appointment'],
    'doctor': ["Today's appointments", 'Write diagnosis'],
    'nurse': ["Today's appointments", 'Record vital signs'],
    'manager': ['Clinic statistics'],
    'admin': ['Add staff'],
  };

  Future<void> _confirmSignOut() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need your password to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    // The AuthGate hears the sign-out and shows Login with the stack cleared.
    if (yes == true) await Supabase.instance.client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RowGuard'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: _confirmSignOut,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _staff = fetchCurrentStaff());
          await _staff;
        },
        child: FutureBuilder<StaffMember?>(
          future: _staff,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _Message(
                'Could not load your details. Pull down to try again.',
              );
            }
            final staff = snapshot.data;
            if (staff == null) {
              // No active staff row: unknown or deactivated login (SR7).
              return _Message('Your login has no access. Ask your admin.');
            }
            final theme = Theme.of(context);
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Hello, ${staff.fullName}',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Chip(label: Text('Role: ${staff.role}')),
                const SizedBox(height: 24),
                Text('Your screens', style: theme.textTheme.titleMedium),
                for (final name
                    in _screensByRole[staff.role] ?? const <String>[])
                  ListTile(
                    leading: const Icon(Icons.chevron_right),
                    title: Text(name),
                    subtitle: const Text('Coming next'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    // A ListView so pull-to-refresh still works on an error screen.
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 120),
        Text(text, textAlign: TextAlign.center),
      ],
    );
  }
}
