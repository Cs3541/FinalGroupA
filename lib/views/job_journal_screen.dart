import 'package:flutter/material.dart';

import '../models/job_journal.dart';
import 'job_journal_editor.dart';
import 'job_journal_comparison.dart';

class JobJournalScreen extends StatefulWidget {
  const JobJournalScreen({super.key, this.repository});
  final JobJournalRepository? repository;
  @override
  State<JobJournalScreen> createState() => _JobJournalScreenState();
}

class _JobJournalScreenState extends State<JobJournalScreen> {
  late final JobJournalRepository _repository;
  Stream<List<JobJournalEntry>>? _entries;
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? JobJournalRepository();
    _load();
  }

  void _load() {
    try {
      _entries = _repository.watch();
    } catch (_) {
      _entries = Stream.error(StateError('Could not open the journal.'));
    }
  }

  void _edit([JobJournalEntry? entry]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => JobJournalEditor(repository: _repository, entry: entry),
      ),
    );
  }

  Future<void> _delete(JobJournalEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete journal entry?'),
        content: Text(
          'Delete your notes for ${entry.role} at ${entry.company}?',
        ),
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
      await _repository.delete(entry.id);
      if (mounted) setState(() => _selected.remove(entry.id));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete the entry. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Search Journal'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: StreamBuilder<List<JobJournalEntry>>(
        stream: _entries,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load your journal. Please try again.'),
                  TextButton(
                    onPressed: () => setState(_load),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!;
          if (entries.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No journal entries yet. Add an entry to record your job-search experience.',
                ),
              ),
            );
          }
          final selected = entries
              .where((entry) => _selected.contains(entry.id))
              .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Select two entries to compare positions using your preferences and interview experiences.',
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      icon: const Icon(Icons.compare_arrows),
                      label: Text('Compare (${selected.length}/2)'),
                      onPressed: selected.length != 2
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => JobJournalComparison(
                                  first: selected[0],
                                  second: selected[1],
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final checked = _selected.contains(entry.id);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text('${entry.company} — ${entry.role}'),
                              subtitle: Text(
                                'Preference fit: ${entry.preferenceRating}/5\nInterview: ${entry.interviewRating == null ? 'Not rated' : '${entry.interviewRating}/5'}',
                              ),
                              value: checked,
                              onChanged: !checked && selected.length == 2
                                  ? null
                                  : (value) => setState(() {
                                      if (value == true) {
                                        _selected.add(entry.id);
                                      } else {
                                        _selected.remove(entry.id);
                                      }
                                    }),
                            ),
                            if (entry.impressions.isNotEmpty)
                              Text(
                                entry.impressions,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _edit(entry),
                                  icon: const Icon(Icons.edit),
                                  label: const Text('View / edit'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _delete(entry),
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
    );
  }
}
