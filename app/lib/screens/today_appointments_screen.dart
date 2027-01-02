import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/clinic_colors.dart';
import 'package:rowguard/hospital_time.dart';
import 'package:rowguard/screens/diagnosis_screen.dart';
import 'package:rowguard/screens/vital_signs_screen.dart';

/// Screen 3 (FR2): today's appointments.
/// - doctor: only their own (the database filters, not the app)
/// - nurse and receptionist: the whole day
/// Reception can also change an appointment's status (FR4).
/// Shows patient NAME only: no date of birth, NHS number or diagnosis.
class TodayAppointmentsScreen extends StatefulWidget {
  const TodayAppointmentsScreen({super.key, required this.role});
  final String role;

  @override
  State<TodayAppointmentsScreen> createState() =>
      _TodayAppointmentsScreenState();
}

class _TodayAppointmentsScreenState extends State<TodayAppointmentsScreen> {
  late Future<List<Appointment>> _appointments = fetchTodayAppointments();

  // Tapping a patient opens what that role does next. Reception never gets
  // a path to clinical screens; the database would refuse them anyway.
  Future<void> _open(Appointment a) async {
    final screen = switch (widget.role) {
      'nurse' => VitalSignsScreen(a),
      'doctor' => DiagnosisScreen(a),
      _ => null,
    };
    if (screen == null) return _changeStatus(a);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _reload() async {
    final next = fetchTodayAppointments();
    setState(() => _appointments = next);
    await next;
  }

  Future<void> _changeStatus(Appointment a) async {
    final status = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text('${a.patientName} · ${time12(a.startsAt)}')),
              for (final s in const [
                'booked',
                'attended',
                'cancelled',
                'no_show',
              ])
                ListTile(
                  leading: Icon(
                    s == a.status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(_label(s)),
                  onTap: () => Navigator.pop(context, s),
                ),
            ],
          ),
        ),
      ),
    );
    if (status == null || status == a.status || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await updateAppointmentStatus(a.id, status);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Marked as ${_label(status)}.'
                : 'Not saved: you are not allowed to change this booking.',
          ),
        ),
      );
      if (saved) await _reload();
    } on PostgrestException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            dbErrorMessage(
              e,
              duplicate: 'That doctor already has a booking at that time.',
            ),
          ),
        ),
      );
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('No connection. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Today's appointments")),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Appointment>>(
          future: _appointments,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const _Note(
                'Could not load appointments. Pull down to try again.',
              );
            }
            final list = snapshot.data ?? const <Appointment>[];
            if (list.isEmpty) {
              // An empty list can also mean the database refused the rows.
              return const _Note('No appointments for you today.');
            }
            // One section per clinic (A to Z), times in order inside it.
            final byClinic = <String, List<Appointment>>{};
            for (final a in list) {
              byClinic.putIfAbsent(a.clinicName, () => []).add(a);
            }
            final clinics = byClinic.keys.toList()..sort();
            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                for (final clinic in clinics) ...[
                  _ClinicHeader(clinic, byClinic[clinic]!.length),
                  for (final a in byClinic[clinic]!)
                    DecoratedBox(
                      // Coloured edge = this clinic, so rows never get mixed up.
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: clinicColor(clinic),
                            width: 6,
                          ),
                          bottom: BorderSide(
                            color: Theme.of(context).dividerColor,
                          ),
                        ),
                      ),
                      child: ListTile(
                        leading: Text(
                          time12(a.startsAt),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        title: Text(a.patientName),
                        // The section already names the clinic.
                        subtitle: widget.role == 'doctor'
                            ? null
                            : Text(a.doctorName),
                        trailing: _StatusChip(a.status),
                        onTap: () => _open(a),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Coloured band with the clinic's name and how many appointments it has.
class _ClinicHeader extends StatelessWidget {
  const _ClinicHeader(this.clinic, this.count);
  final String clinic;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = clinicColor(clinic);
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: color.withValues(alpha: 0.12),
      child: Row(
        children: [
          Icon(Icons.local_hospital, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              clinic,
              style: text.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            count == 1 ? '1 appointment' : '$count appointments',
            style: text.bodyMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

String _label(String status) => switch (status) {
  'no_show' => 'No-show',
  _ => status[0].toUpperCase() + status.substring(1),
};

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (status) {
      'attended' => Colors.green.shade700,
      'cancelled' => colors.outline,
      'no_show' => colors.error,
      _ => colors.primary,
    };
    return Chip(
      label: Text(_label(status), style: TextStyle(color: color)),
      side: BorderSide(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    // A ListView so pull-to-refresh still works.
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 120),
        Text(text, textAlign: TextAlign.center),
      ],
    );
  }
}
