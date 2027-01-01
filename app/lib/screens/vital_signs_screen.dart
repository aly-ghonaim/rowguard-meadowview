import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/clinical_data.dart';
import 'package:rowguard/validators.dart';
import 'package:rowguard/widgets/clinical_widgets.dart';

/// Screen 4 (FR5, nurse): record vital signs for one of today's
/// appointments. Reads and writes vital_signs only; no diagnosis.
/// The nurse's name is added by the database from her login (SR8b).
class VitalSignsScreen extends StatefulWidget {
  const VitalSignsScreen(this.appointment, {super.key});
  final Appointment appointment;

  @override
  State<VitalSignsScreen> createState() => _VitalSignsScreenState();
}

class _VitalSignsScreenState extends State<VitalSignsScreen> {
  final _form = GlobalKey<FormState>();
  final _systolic = TextEditingController();
  final _diastolic = TextEditingController();
  final _heartRate = TextEditingController();
  final _temperature = TextEditingController();
  final _weight = TextEditingController();
  late Future<List<Map<String, dynamic>>> _saved = fetchVitals(
    widget.appointment.id,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _systolic,
      _diastolic,
      _heartRate,
      _temperature,
      _weight,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  num? _num(TextEditingController c) => num.tryParse(c.text.trim());

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final together = validateVitalsTogether(
      systolic: _num(_systolic),
      diastolic: _num(_diastolic),
      heartRate: _num(_heartRate),
      temperature: _num(_temperature),
      weight: _num(_weight),
    );
    if (together != null) {
      setState(() => _error = together);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await saveVitals(
        appointmentId: widget.appointment.id,
        systolic: _num(_systolic)?.toInt(),
        diastolic: _num(_diastolic)?.toInt(),
        heartRate: _num(_heartRate)?.toInt(),
        temperature: _num(_temperature)?.toDouble(),
        weight: _num(_weight)?.toDouble(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vital signs saved.')));
      for (final c in [
        _systolic,
        _diastolic,
        _heartRate,
        _temperature,
        _weight,
      ]) {
        c.clear();
      }
      setState(() => _saved = fetchVitals(widget.appointment.id));
    } on PostgrestException catch (e) {
      setState(() => _error = dbErrorMessage(e, duplicate: 'Already saved.'));
    } on Exception {
      setState(() => _error = 'No connection. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    TextEditingController c,
    String label,
    String unit,
    num min,
    num max, {
    bool whole = true,
  }) => TextFormField(
    controller: c,
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      border: const OutlineInputBorder(),
    ),
    keyboardType: TextInputType.numberWithOptions(decimal: !whole),
    textInputAction: TextInputAction.next,
    validator: (v) => validateReading(v, min, max, whole: whole),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Record vital signs')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppointmentHeader(widget.appointment),
              const SizedBox(height: 16),
              Text('Already recorded', style: theme.textTheme.titleMedium),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _saved,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const LinearProgressIndicator();
                  }
                  if (snap.hasError) return const Text('Could not load.');
                  return VitalsList(snap.data ?? const []);
                },
              ),
              const SizedBox(height: 16),
              Text('New readings', style: theme.textTheme.titleMedium),
              const Text('Leave blank anything you did not measure.'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(_systolic, 'Systolic', 'mmHg', 40, 300),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(_diastolic, 'Diastolic', 'mmHg', 20, 200),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(_heartRate, 'Heart rate', 'bpm', 20, 300),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      _temperature,
                      'Temperature',
                      '°C',
                      25,
                      45,
                      whole: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      _weight,
                      'Weight',
                      'kg',
                      0.3,
                      500,
                      whole: false,
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save),
                label: const Text('Save readings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
