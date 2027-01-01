import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/booking_data.dart';
import 'package:rowguard/validators.dart';

/// FR3 (receptionist): register a new patient. Pops with the new patient so
/// the booking screen can select them straight away.
class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _form = GlobalKey<FormState>();
  final _nhs = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  DateTime? _dob;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nhs.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 40),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Date of birth',
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    final valid = _form.currentState!.validate();
    if (_dob == null) setState(() => _error = 'Pick the date of birth.');
    if (!valid || _dob == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final patient = await addPatient(
        nhsNumber: _nhs.text.trim(),
        fullName: _name.text.trim(),
        dateOfBirth: _dob!,
        phone: _phone.text,
      );
      if (mounted) Navigator.pop(context, patient);
    } on PostgrestException catch (e) {
      setState(
        () => _error = dbErrorMessage(
          e,
          duplicate: 'A patient with this NHS number already exists.',
        ),
      );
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
      appBar: AppBar(title: const Text('New patient')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: _nhs,
                decoration: const InputDecoration(
                  labelText: 'NHS number (10 digits)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 10,
                validator: validateNhsNumber,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                validator: validateFullName,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDob,
                icon: const Icon(Icons.cake_outlined),
                label: Text(
                  _dob == null
                      ? 'Date of birth'
                      : 'Born ${_dob!.day}/${_dob!.month}/${_dob!.year}',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(
                  labelText: 'Phone (optional)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save patient'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
