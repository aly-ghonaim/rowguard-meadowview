import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/clinical_data.dart';
import 'package:rowguard/hospital_time.dart';
import 'package:rowguard/widgets/clinical_widgets.dart';

/// Screen 5 (FR6, doctor): the nurse's readings and the diagnosis for one
/// of the doctor's OWN appointments. RLS returns nothing and refuses the
/// save for anyone else's patient (SR1, SR2).
class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen(this.appointment, {super.key});
  final Appointment appointment;

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final _form = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _notes = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _vitals = fetchVitals(
    widget.appointment.id,
  );
  late Future<List<Map<String, dynamic>>> _diagnoses = fetchDiagnoses(
    widget.appointment.id,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await saveDiagnosis(
        appointmentId: widget.appointment.id,
        description: _description.text,
        notes: _notes.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Diagnosis saved.')));
      _description.clear();
      _notes.clear();
      setState(() => _diagnoses = fetchDiagnoses(widget.appointment.id));
    } on PostgrestException catch (e) {
      setState(() => _error = dbErrorMessage(e, duplicate: 'Already saved.'));
    } on Exception {
      setState(() => _error = 'No connection. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnosis')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppointmentHeader(widget.appointment),
              const SizedBox(height: 16),
              Text('Vital signs', style: theme.textTheme.titleMedium),
              _Loaded(future: _vitals, builder: (rows) => VitalsList(rows)),
              const SizedBox(height: 16),
              Text('Diagnosis so far', style: theme.textTheme.titleMedium),
              _Loaded(
                future: _diagnoses,
                builder: (rows) => rows.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('None written yet.'),
                      )
                    : Column(
                        children: [
                          for (final d in rows)
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.description_outlined),
                                title: Text(d['description'] as String),
                                subtitle: Text(
                                  [
                                    time12(
                                      toHospital(
                                        DateTime.parse(
                                          d['recorded_at'] as String,
                                        ),
                                      ),
                                    ),
                                    if (d['notes'] != null)
                                      d['notes'] as String,
                                  ].join(' · '),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              Text('Write diagnosis', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(
                  labelText: 'Diagnosis',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (v?.trim() ?? '').isEmpty ? 'Enter the diagnosis.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save),
                label: const Text('Save diagnosis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.future, required this.builder});
  final Future<List<Map<String, dynamic>>> future;
  final Widget Function(List<Map<String, dynamic>>) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: future,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const LinearProgressIndicator();
      }
      if (snap.hasError) return const Text('Could not load.');
      return builder(snap.data ?? const []);
    },
  );
}
