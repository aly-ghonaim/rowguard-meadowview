import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/clinic_colors.dart';
import 'package:rowguard/hospital_time.dart';
import 'package:rowguard/screens/book_appointment_screen.dart';
import 'package:rowguard/screens/today_appointments_screen.dart';
import 'package:rowguard/security_check.dart';
import 'package:rowguard/staff.dart';

/// Home dashboard: who you are, today's numbers for YOUR role, and your
/// screens. Every number comes from the database through RLS, so a doctor's
/// counts are their own patients only and a manager sees counts, not names.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<StaffMember?> _staff = fetchCurrentStaff();
  int _refreshes = 0; // bumps the dashboard so it reloads its numbers

  // Each role's screens (from the Phase 1 wireframes). Manager and admin have
  // only the dashboard. The menu is for usability only: the database still
  // refuses anything a role is not allowed to do.
  static List<(String, IconData, Widget Function())> _screensFor(String role) =>
      switch (role) {
        'receptionist' => [
          (
            "Today's appointments",
            Icons.today,
            () => const TodayAppointmentsScreen(role: 'receptionist'),
          ),
          (
            'Book appointment',
            Icons.event_available,
            () => const BookAppointmentScreen(),
          ),
        ],
        'doctor' => [
          (
            'My patients today: tap one to diagnose',
            Icons.today,
            () => const TodayAppointmentsScreen(role: 'doctor'),
          ),
        ],
        'nurse' => [
          (
            "Today's patients: tap one for vital signs",
            Icons.monitor_heart_outlined,
            () => const TodayAppointmentsScreen(role: 'nurse'),
          ),
        ],
        _ => const [],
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

  Future<void> _refresh() async {
    final next = fetchCurrentStaff();
    setState(() {
      _staff = next;
      _refreshes++;
    });
    await next;
  }

  Future<void> _open(Widget Function() builder) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => builder()));
    // Back from a screen that may have changed data: update the numbers.
    if (mounted) setState(() => _refreshes++);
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
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<StaffMember?>(
            future: _staff,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const _Message(
                  'Could not load your details. Pull down to try again.',
                );
              }
              final staff = snapshot.data;
              if (staff == null) {
                // No active staff row: unknown or deactivated login (SR7).
                return const _Message(
                  'Your login has no access. Ask your admin.',
                );
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Header(staff),
                  const SizedBox(height: 16),
                  _Dashboard(staff.role, key: ValueKey(_refreshes)),
                  if (_screensFor(staff.role).isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Your screens',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                  ],
                  for (final (name, icon, builder) in _screensFor(staff.role))
                    Card(
                      child: ListTile(
                        leading: Icon(icon),
                        title: Text(name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(builder),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SecurityCheckButton(staff.role),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Name, role and today's date in hospital time.
class _Header extends StatelessWidget {
  const _Header(this.staff);
  final StaffMember staff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = hospitalNow();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$greeting,', style: theme.textTheme.titleMedium),
            Text(staff.fullName, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.badge_outlined, size: 18),
                  label: Text(_roleName(staff.role)),
                ),
                Text(
                  '${dayLabel(now)} · ${time12(now)} UK time',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _roleName(String role) => role[0].toUpperCase() + role.substring(1);

/// The numbers for one role. Loads its own data; a new key reloads it.
class _Dashboard extends StatelessWidget {
  const _Dashboard(this.role, {super.key});
  final String role;

  @override
  Widget build(BuildContext context) => switch (role) {
    'receptionist' || 'doctor' || 'nurse' => _Load(
      load: fetchTodayAppointments,
      builder: (list) => _TodaySummary(list, showDoctor: role != 'doctor'),
    ),
    'manager' => _Load(load: fetchClinicStats, builder: _ClinicStats.new),
    'admin' => _Load(load: fetchStaffCounts, builder: _StaffSummary.new),
    _ => const SizedBox.shrink(),
  };
}

/// Today's counts and the next patient due.
class _TodaySummary extends StatelessWidget {
  const _TodaySummary(this.list, {required this.showDoctor});
  final List<Appointment> list;
  final bool showDoctor;

  @override
  Widget build(BuildContext context) {
    final now = hospitalNow();
    int count(String s) => list.where((a) => a.status == s).length;
    final upcoming = list
        .where((a) => a.status == 'booked' && a.startsAt.isAfter(now))
        .toList();
    final next = upcoming.isEmpty ? null : upcoming.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatRow([
          ('Today', list.length - count('cancelled'), Icons.event),
          ('Still to come', upcoming.length, Icons.schedule),
          ('Attended', count('attended'), Icons.check_circle_outline),
          ('No-show', count('no_show'), Icons.person_off_outlined),
        ]),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.alarm,
              color: next == null ? null : clinicColor(next.clinicName),
            ),
            title: Text(
              next == null
                  ? 'No more appointments today'
                  : 'Next: ${time12(next.startsAt)} · ${next.patientName}',
            ),
            subtitle: next == null
                ? null
                : Text(
                    showDoctor
                        ? '${next.clinicName} · ${next.doctorName}'
                        : next.clinicName,
                  ),
          ),
        ),
      ],
    );
  }
}

/// Manager: per-clinic counts from the statistics view. No patient names.
class _ClinicStats extends StatelessWidget {
  const _ClinicStats(this.rows);
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    int total(String col) =>
        rows.fold(0, (sum, r) => sum + (r[col] as num).toInt());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatRow([
          ('Today', total('today'), Icons.event),
          ('Booked', total('booked'), Icons.schedule),
          ('Attended', total('attended'), Icons.check_circle_outline),
          ('No-show', total('no_show'), Icons.person_off_outlined),
        ]),
        const SizedBox(height: 12),
        for (final r in rows)
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_hospital_outlined),
              title: Text(r['clinic_name'] as String),
              subtitle: Text(
                '${r['today']} today · ${r['booked']} booked · '
                '${r['attended']} attended · ${r['cancelled']} cancelled · '
                '${r['no_show']} no-show (all time)',
              ),
            ),
          ),
      ],
    );
  }
}

/// Admin: how many active staff per role, and deactivated logins.
class _StaffSummary extends StatelessWidget {
  const _StaffSummary(this.counts);
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) => _StatRow([
    ('Doctors', counts['doctor'] ?? 0, Icons.medical_services_outlined),
    ('Nurses', counts['nurse'] ?? 0, Icons.healing_outlined),
    ('Reception', counts['receptionist'] ?? 0, Icons.support_agent),
    ('Deactivated', counts['inactive'] ?? 0, Icons.block),
  ]);
}

/// Number tiles, two per row. Rows grow with the text, so labels wrap
/// instead of being cut off at large font sizes (accessibility).
class _StatRow extends StatelessWidget {
  const _StatRow(this.stats);
  final List<(String, int, IconData)> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget tile((String, int, IconData) stat) {
      final (label, value, icon) = stat;
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$value', style: theme.textTheme.headlineSmall),
                    Text(label, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < stats.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            // Both tiles in a row take the taller one's height.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tile(stats[i])),
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < stats.length
                        ? tile(stats[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Spinner, then [builder], or a short message if the load failed.
class _Load<T> extends StatefulWidget {
  const _Load({required this.load, required this.builder});
  final Future<T> Function() load;
  final Widget Function(T data) builder;

  @override
  State<_Load<T>> createState() => _LoadState<T>();
}

class _LoadState<T> extends State<_Load<T>> {
  // Loaded once per widget, so a rebuild does not fire the request again.
  late final Future<T> _future = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snap.hasError || !snap.hasData) {
        return const Text('Could not load your numbers. Pull down to retry.');
      }
      return widget.builder(snap.data as T);
    },
  );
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
