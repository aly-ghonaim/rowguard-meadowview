import 'package:flutter/material.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/clinic_colors.dart';
import 'package:rowguard/clinical_data.dart';
import 'package:rowguard/hospital_time.dart';

/// Which patient and appointment this screen is about, in the clinic colour.
class AppointmentHeader extends StatelessWidget {
  const AppointmentHeader(this.appointment, {super.key});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final color = clinicColor(appointment.clinicName);
    final text = Theme.of(context).textTheme;
    return Card(
      color: color.withValues(alpha: 0.10),
      child: ListTile(
        leading: Icon(Icons.person, color: color, size: 32),
        title: Text(appointment.patientName, style: text.titleLarge),
        subtitle: Text(
          '${time12(appointment.startsAt)} · ${appointment.clinicName}',
        ),
      ),
    );
  }
}

/// Readings already saved for the appointment, or a note if none.
class VitalsList extends StatelessWidget {
  const VitalsList(this.rows, {super.key});
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('No vital signs recorded yet.'),
      );
    }
    return Column(
      children: [
        for (final r in rows)
          ListTile(
            dense: true,
            leading: const Icon(Icons.monitor_heart_outlined),
            title: Text(vitalsSummary(r)),
            subtitle: Text(
              '${time12(toHospital(DateTime.parse(r['recorded_at'] as String)))}'
              ' · recorded by ${(r['nurse'] as Map?)?['full_name'] ?? 'a nurse'}',
            ),
          ),
      ],
    );
  }
}
