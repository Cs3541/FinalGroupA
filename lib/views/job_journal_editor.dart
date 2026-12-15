import 'package:flutter/material.dart';

import '../models/job_journal.dart';

class JobJournalEditor extends StatefulWidget {
  const JobJournalEditor({super.key, required this.repository, this.entry});
  final JobJournalRepository repository;
  final JobJournalEntry? entry;
  @override
  State<JobJournalEditor> createState() => _JobJournalEditorState();
}

class _JobJournalEditorState extends State<JobJournalEditor> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late int _preferenceRating;
  late int _interviewRating;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _fields = {
      'Company': TextEditingController(text: entry?.company),
      'Job title': TextEditingController(text: entry?.role),
      'What I like about the job / company': TextEditingController(
        text: entry?.likes,
      ),
      'First impressions': TextEditingController(text: entry?.impressions),
      'Challenges': TextEditingController(text: entry?.challenges),
      'How can I prepare for the interview?': TextEditingController(
        text: entry?.improvements,
      ),
      'My preferences and how this job fits': TextEditingController(
        text: entry?.preferences,
      ),
    };
    _preferenceRating = entry?.preferenceRating ?? 3;
    _interviewRating = entry?.interviewRating ?? 0;
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    String field(String label) => _fields[label]!.text.trim();
    try {
      await widget.repository.save(
        JobJournalEntry(
          id: widget.entry?.id ?? '',
          company: field('Company'),
          role: field('Job title'),
          likes: field('What I like about the job / company'),
          impressions: field('First impressions'),
          challenges: field('Challenges'),
          improvements: field('How can I prepare for the interview?'),
          preferences: field('My preferences and how this job fits'),
          preferenceRating: _preferenceRating,
          interviewRating: _interviewRating == 0 ? null : _interviewRating,
        ),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save your entry. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.entry == null ? 'New journal entry' : 'Edit journal entry',
          ),
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final field in _fields.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextFormField(
                    key: ValueKey(field.key),
                    controller: field.value,
                    enabled: !_saving,
                    minLines: field.key == 'Company' || field.key == 'Job title'
                        ? 1
                        : 2,
                    maxLines: field.key == 'Company' || field.key == 'Job title'
                        ? 1
                        : 4,
                    maxLength:
                        field.key == 'Company' || field.key == 'Job title'
                        ? 150
                        : 2000,
                    decoration: InputDecoration(
                      labelText: field.key,
                      border: const OutlineInputBorder(),
                      helperText:
                          field.key == 'My preferences and how this job fits'
                          ? 'For example: salary, location, schedule, culture, growth.'
                          : null,
                    ),
                    validator:
                        field.key == 'Company' || field.key == 'Job title'
                        ? (value) => (value == null || value.trim().isEmpty
                              ? 'Enter ${field.key.toLowerCase()}.'
                              : null)
                        : null,
                  ),
                ),
              DropdownButtonFormField<int>(
                initialValue: _preferenceRating,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'How well does this job fit my preferences?',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(
                  5,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(
                      '${i + 1} / 5${i == 0
                          ? ' — Poor fit'
                          : i == 4
                          ? ' — Excellent fit'
                          : ''}',
                    ),
                  ),
                ),
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _preferenceRating = value!),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                initialValue: _interviewRating,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Interview experience',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(
                    value: 0,
                    child: Text('Not interviewed / not rated'),
                  ),
                  ...List.generate(
                    5,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(
                        '${i + 1} / 5${i == 0
                            ? ' — Poor'
                            : i == 4
                            ? ' — Excellent'
                            : ''}',
                      ),
                    ),
                  ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _interviewRating = value!),
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_error!, style: TextStyle(color: colors.error)),
                ),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
