import 'package:flutter/material.dart';

import '../models/interview.dart';
import '../presenters/calendar_presenter.dart';
import '../models/practice.dart';
import '../widgets/practice_fields.dart';
import 'calendar_month_grid.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.repository});
  final InterviewRepository? repository;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarPresenter _presenter;

  @override
  void initState() {
    super.initState();
    _presenter = CalendarPresenter(repository: widget.repository)..load();
  }

  @override
  void dispose() {
    _presenter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _presenter,
      builder: (context, _) {
        final interviews = _presenter.interviewsOn(_presenter.selectedDate);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Interview Calendar'),
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            actions: [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: colors.onPrimary),
                onPressed: () => _presenter.selectDay(DateTime.now()),
                child: const Text('Today'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => _presenter.moveMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      labels.formatMonthYear(_presenter.displayedMonth),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => _presenter.moveMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              CalendarMonthGrid(presenter: _presenter),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('• Interview scheduled   ·   Underline: today'),
              ),
              Text(
                labels.formatFullDate(_presenter.selectedDate),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_presenter.loading) const LinearProgressIndicator(),
              if (_presenter.error != null) ...[
                Text(_presenter.error!, style: TextStyle(color: colors.error)),
                TextButton(
                  onPressed: _presenter.load,
                  child: const Text('Retry'),
                ),
              ] else if (!_presenter.loading && interviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No interviews scheduled for this day. Add an interview to get started.',
                  ),
                ),
              ...interviews.map(
                (interview) => Card(
                  child: ListTile(
                    title: Text('${interview.company} — ${interview.role}'),
                    subtitle: Text(
                      [
                        labels.formatTimeOfDay(
                          TimeOfDay.fromDateTime(interview.startsAt),
                          alwaysUse24HourFormat:
                              MediaQuery.alwaysUse24HourFormatOf(context),
                        ),
                        if (interview.location.isNotEmpty) interview.location,
                        if (interview.notes.isNotEmpty) interview.notes,
                      ].join('\n'),
                    ),
                    isThreeLine: false,
                    onTap: () => _edit(interview),
                    trailing: IconButton(
                      tooltip: 'Delete interview',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(interview),
                    ),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'calendarFab',
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Add interview'),
          ),
        );
      },
    );
  }

  Future<void> _edit([Interview? interview]) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _InterviewDialog(presenter: _presenter, interview: interview),
    );
  }

  Future<void> _delete(Interview interview) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete interview?'),
        content: Text('Remove the interview with ${interview.company}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _presenter.delete(interview);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete interview. Please try again.'),
          ),
        );
      }
    }
  }
}

class _InterviewDialog extends StatefulWidget {
  const _InterviewDialog({required this.presenter, this.interview});
  final CalendarPresenter presenter;
  final Interview? interview;

  @override
  State<_InterviewDialog> createState() => _InterviewDialogState();
}

class _InterviewDialogState extends State<_InterviewDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _company;
  late final TextEditingController _role;
  late final TextEditingController _location;
  late final TextEditingController _notes;
  late DateTime _date;
  late TimeOfDay _time;
  PracticeSettings? _practice;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final item = widget.interview;
    _company = TextEditingController(text: item?.company);
    _role = TextEditingController(text: item?.role);
    _location = TextEditingController(text: item?.location);
    _notes = TextEditingController(text: item?.notes);
    _practice = item?.practice;
    _date = item?.startsAt ?? widget.presenter.selectedDate;
    _time = item == null
        ? const TimeOfDay(hour: 9, minute: 0)
        : TimeOfDay.fromDateTime(item.startsAt);
  }

  @override
  void dispose() {
    for (final controller in [_company, _role, _location, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(
          widget.interview == null ? 'Add interview' : 'Edit interview',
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
                  for (final field in [
                    (_company, 'Company'),
                    (_role, 'Job title'),
                  ])
                    TextFormField(
                      controller: field.$1,
                      enabled: !_saving,
                      decoration: InputDecoration(labelText: field.$2),
                      maxLength: 150,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter ${field.$2.toLowerCase()}.'
                          : null,
                    ),
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2200, 12, 31),
                            );
                            if (date != null && mounted) {
                              setState(() => _date = date);
                            }
                          },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(labels.formatMediumDate(_date)),
                  ),
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _time,
                            );
                            if (time != null && mounted) {
                              setState(() => _time = time);
                            }
                          },
                    icon: const Icon(Icons.schedule),
                    label: Text(_time.format(context)),
                  ),
                  PracticeFields(
                    interview: DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute),
                    value: _practice,
                    onChanged: _saving ? null : (value) => setState(() => _practice = value),
                  ),
                  TextFormField(
                    controller: _location,
                    enabled: !_saving,
                    maxLength: 300,
                    decoration: const InputDecoration(
                      labelText: 'Location or meeting link (optional)',
                    ),
                  ),
                  TextFormField(
                    controller: _notes,
                    enabled: !_saving,
                    maxLength: 2000,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                    ),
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
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final startsAt = DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      );
      if (widget.interview?.jobId != null &&
          !startsAt.isAfter(DateTime.now())) {
        setState(() {
          _saving = false;
          _error = 'Choose a future interview time.';
        });
        return;
      }
      await widget.presenter.save(
        Interview(
          id: widget.interview?.id ?? '',
          jobId: widget.interview?.jobId,
          company: _company.text.trim(),
          role: _role.text.trim(),
          startsAt: startsAt,
          practice: _practice,
          location: _location.text.trim(),
          notes: _notes.text.trim(),
        ),
      );
      if (!mounted) return;
      widget.presenter.selectDay(startsAt);
      setState(() => _saving = false);
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save interview. Please try again.';
        });
      }
    }
  }
}
