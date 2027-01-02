import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rowguard/appointments.dart';
import 'package:rowguard/booking_data.dart';
import 'package:rowguard/hospital_time.dart';
import 'package:rowguard/screens/add_patient_screen.dart';

/// Screen 2 (FR1, receptionist): book an appointment in five steps:
/// patient -> clinic -> a doctor who works there -> one of that doctor's
/// days -> a free 30-minute time. Only real choices are offered, but the
/// DATABASE still checks every booking (schedule trigger + no double
/// booking), so a tampered request is refused anyway.
/// Never shows a diagnosis or vital signs: reception has no path to them.
class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _search = TextEditingController();
  late final Future<List<Option>> _clinics = fetchClinics();

  List<Option> _results = const [];
  bool _searching = false;
  Option? _patient;
  Option? _clinic;
  Future<List<ClinicDoctor>>? _doctors;
  ClinicDoctor? _doctor;
  DateTime? _day;
  Future<List<DateTime>>? _slots;
  DateTime? _slot;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    setState(() => _searching = true);
    try {
      final found = await searchPatients(_search.text);
      setState(() => _results = found);
    } on Exception {
      setState(() => _error = 'Search failed. Check your connection.');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _newPatient() async {
    final created = await Navigator.push<Option>(
      context,
      MaterialPageRoute(builder: (_) => const AddPatientScreen()),
    );
    if (created != null) setState(() => _patient = created);
  }

  // Each choice clears the choices after it, so a stale doctor or time can
  // never be booked at the wrong clinic.
  void _pickClinic(Option c) => setState(() {
    _clinic = c;
    _doctors = fetchClinicDoctors(c.id);
    _doctor = null;
    _day = null;
    _slots = null;
    _slot = null;
  });

  void _pickDoctor(ClinicDoctor d) => setState(() {
    _doctor = d;
    _day = null;
    _slots = null;
    _slot = null;
  });

  void _pickDay(DateTime day) => setState(() {
    _day = day;
    _slot = null;
    _slots = fetchFreeSlots(
      clinicId: _clinic!.id,
      doctorId: _doctor!.id,
      day: day,
    );
  });

  Future<void> _book() async {
    final patient = _patient, clinic = _clinic, doctor = _doctor;
    final slot = _slot;
    if (patient == null || clinic == null || doctor == null || slot == null) {
      setState(() => _error = 'Choose a patient, clinic, doctor and time.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await bookAppointment(
        patientId: patient.id,
        doctorId: doctor.id,
        clinicId: clinic.id,
        startsAt: slot,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booked: ${dayLabel(slot)}, ${time12(slot)} with ${doctor.name}.',
          ),
        ),
      );
      Navigator.pop(context);
    } on PostgrestException catch (e) {
      // Refresh the times so a taken one disappears.
      _pickDay(_day!);
      setState(
        () => _error = dbErrorMessage(
          e,
          duplicate: 'Someone just took that time. Pick another.',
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
      appBar: AppBar(title: const Text('Book appointment')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const _Step(1, 'Patient'),
            ..._patientStep(),
            const _Step(2, 'Clinic'),
            _clinicStep(),
            if (_clinic != null) ...[const _Step(3, 'Doctor'), _doctorStep()],
            if (_doctor != null) ...[const _Step(4, 'Day'), _dayStep()],
            if (_day != null) ...[
              const _Step(5, 'Time (UK time)'),
              _timeStep(),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving || _slot == null || _patient == null
                  ? null
                  : _book,
              icon: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.event_available),
              label: Text(
                _slot == null
                    ? 'Book appointment'
                    : 'Book ${dayLabel(_slot!)}, ${time12(_slot!)}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _patientStep() {
    if (_patient != null) {
      return [
        Card(
          child: ListTile(
            leading: const Icon(Icons.person),
            title: Text(_patient!.label),
            trailing: IconButton(
              tooltip: 'Change patient',
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _patient = null),
            ),
          ),
        ),
      ];
    }
    return [
      TextField(
        controller: _search,
        decoration: InputDecoration(
          labelText: 'Search by name or NHS number',
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: _runSearch,
          ),
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _runSearch(),
      ),
      if (_searching) const LinearProgressIndicator(),
      for (final p in _results)
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(p.label),
          onTap: () => setState(() => _patient = p),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _newPatient,
          icon: const Icon(Icons.person_add_alt),
          label: const Text('New patient'),
        ),
      ),
    ];
  }

  Widget _clinicStep() => _Loader<List<Option>>(
    future: _clinics,
    failure: 'Could not load clinics.',
    builder: (clinics) => Column(
      children: [
        for (final c in clinics)
          _Choice(
            icon: Icons.local_hospital_outlined,
            title: c.label,
            selected: _clinic?.id == c.id,
            onTap: () => _pickClinic(c),
          ),
      ],
    ),
  );

  Widget _doctorStep() => _Loader<List<ClinicDoctor>>(
    future: _doctors!,
    failure: 'Could not load doctors.',
    builder: (doctors) => doctors.isEmpty
        ? const Text('No doctors work at this clinic yet.')
        : Column(
            children: [
              for (final d in doctors)
                _Choice(
                  icon: Icons.medical_services_outlined,
                  title: d.name,
                  subtitle: d.schedule,
                  selected: _doctor?.id == d.id,
                  onTap: () => _pickDoctor(d),
                ),
            ],
          ),
  );

  Widget _dayStep() {
    final now = hospitalNow();
    final days = workingDays(_doctor!.weekdays, now);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final d in days)
          ChoiceChip(
            label: Text(sqlDate(d) == sqlDate(now) ? 'Today' : dayLabel(d)),
            selected: _day == d,
            onSelected: (_) => _pickDay(d),
          ),
      ],
    );
  }

  Widget _timeStep() => _Loader<List<DateTime>>(
    future: _slots!,
    failure: 'Could not load free times.',
    builder: (slots) => slots.isEmpty
        ? const Text('No free times left on this day. Pick another day.')
        : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in slots)
                ChoiceChip(
                  label: Text(time12(s)),
                  selected: _slot == s,
                  onSelected: (_) => setState(() => _slot = s),
                ),
            ],
          ),
  );
}

/// "1  Patient" step heading.
class _Step extends StatelessWidget {
  const _Step(this.number, this.title);
  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            child: Text('$number', style: theme.textTheme.labelMedium),
          ),
          const SizedBox(width: 8),
          Text(title, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// A selectable card (clinic or doctor).
class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: selected ? colors.primaryContainer : null,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: selected ? const Icon(Icons.check_circle) : null,
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}

/// Spinner while loading, a message on failure, else [builder].
class _Loader<T> extends StatelessWidget {
  const _Loader({
    required this.future,
    required this.failure,
    required this.builder,
  });
  final Future<T> future;
  final String failure;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snap.hasError || !snap.hasData) return Text(failure);
      return builder(snap.data as T);
    },
  );
}
