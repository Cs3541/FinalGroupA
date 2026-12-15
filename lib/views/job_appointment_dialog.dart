import 'package:flutter/material.dart';

import '../models/job_search.dart';
import '../models/practice.dart';
import '../widgets/practice_fields.dart';
import '../presenters/job_search.dart';

const confidenceLevels = [
  'Utterly unprepared',
  'Barely ready',
  'Decently confident',
  'Pretty ready',
  'Absolutely prepared',
];

Future<void> showJobAppointment(
  BuildContext context,
  JobSearchPresenter presenter,
  SearchableJob job, {
  bool tracking = false,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _JobAppointmentDialog(presenter: presenter, job: job, tracking: tracking),
);

class _JobAppointmentDialog extends StatefulWidget {
  const _JobAppointmentDialog({
    required this.presenter,
    required this.job,
    required this.tracking,
  });
  final JobSearchPresenter presenter;
  final SearchableJob job;
  final bool tracking;
  @override
  State<_JobAppointmentDialog> createState() => _JobAppointmentDialogState();
}

class _JobAppointmentDialogState extends State<_JobAppointmentDialog> {
  late final TextEditingController _company;
  DateTime? _appointment;
  String? _confidence;
  String? _error;
  PracticeSettings? _practice;
  bool _saving = false;
  final _form = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _company = TextEditingController(
      text: widget.job.interviewCompany ?? widget.job.companyName,
    );
    _practice = widget.job.practice;
    _appointment = widget.job.interviewDate;
    _confidence = widget.job.confidenceLevel ?? confidenceLevels[2];
  }

  @override
  void dispose() {
    _company.dispose();
    super.dispose();
  }

  Future<void> _pickAppointment() async {
    final now = DateTime.now();
    final initial = _appointment != null && _appointment!.isAfter(now)
        ? _appointment!
        : now;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 20, 12, 31),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _appointment = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _error = null;
    });
  }

  Future<void> _save(bool schedule) async {
    if (schedule && !_form.currentState!.validate()) return;
    if (schedule &&
        (_appointment == null || !_appointment!.isAfter(DateTime.now()))) {
      setState(() => _error = 'Choose a future interview date and time.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.presenter.save(
        widget.job,
        practice: _practice,
        appointment: schedule ? _appointment : null,
        company: _company.text.trim(),
        confidence: widget.tracking ? _confidence : null,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save job. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text(
        widget.tracking
            ? 'Edit saved job'
            : widget.job.isSaved
            ? 'Schedule interview'
            : 'Save job',
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.job.jobName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (widget.job.isAi)
                  const Text(
                    'This dataset contains career projections. Enter the company for your interview.',
                  ),
                TextFormField(
                  controller: _company,
                  enabled: !_saving,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Interview company',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter the interview company.'
                      : null,
                ),
                TextButton.icon(
                  onPressed: _saving ? null : _pickAppointment,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _appointment == null
                        ? 'Choose interview date & time'
                        : '${MaterialLocalizations.of(context).formatMediumDate(_appointment!)} at ${TimeOfDay.fromDateTime(_appointment!).format(context)}',
                  ),
                ),
                if (widget.tracking)
                  DropdownButtonFormField<String>(
                    initialValue: _confidence,
                    decoration: const InputDecoration(
                      labelText: 'Interview confidence',
                    ),
                    isExpanded: true,
                    items: confidenceLevels
                        .map(
                          (level) => DropdownMenuItem(
                            value: level,
                            child: Text(level),
                          ),
                        )
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _confidence = value),
                  ),
                if (_appointment != null)
                  PracticeFields(
                    interview: _appointment!,
                    value: _practice,
                    onChanged: _saving ? null : (value) => setState(() => _practice = value),
                  ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saving ? null : () => _save(false),
          child: Text(widget.tracking ? 'Save details' : 'Save job'),
        ),
        FilledButton(
          onPressed: _saving ? null : () => _save(true),
          child: Text(_saving ? 'Saving…' : 'Save & schedule'),
        ),
      ],
    ),
  );
}
