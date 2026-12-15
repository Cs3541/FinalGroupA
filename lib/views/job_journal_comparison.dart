import 'package:flutter/material.dart';

import '../models/job_journal.dart';

class JobJournalComparison extends StatelessWidget {
  const JobJournalComparison({
    super.key,
    required this.first,
    required this.second,
  });
  final JobJournalEntry first, second;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final rows = <(String, String, String)>[
      ('Company', first.company, second.company),
      ('Job title', first.role, second.role),
      ('My preferences / fit', first.preferences, second.preferences),
      (
        'Preference fit (higher is better)',
        '${first.preferenceRating} / 5',
        '${second.preferenceRating} / 5',
      ),
      ('What I like', first.likes, second.likes),
      ('First impressions', first.impressions, second.impressions),
      ('Challenges', first.challenges, second.challenges),
      ('How can I prepare for the interview?', first.improvements, second.improvements),
      (
        'Interview experience',
        first.interviewRating == null
            ? 'Not rated'
            : '${first.interviewRating} / 5',
        second.interviewRating == null
            ? 'Not rated'
            : '${second.interviewRating} / 5',
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare job positions'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Compare your notes and ratings to decide which position better fits your preferences.',
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(color: colors.outlineVariant),
              columnWidths: const {
                0: FlexColumnWidth(.9),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.top,
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                  ),
                  children: [
                    for (final title in [
                      'Compare',
                      first.company,
                      second.company,
                    ])
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                for (final row in rows)
                  TableRow(
                    children: [
                      for (final value in [row.$1, row.$2, row.$3])
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(value.isEmpty ? 'No notes' : value),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
