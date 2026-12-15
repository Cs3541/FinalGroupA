import 'package:flutter/material.dart';

import '../models/job_search.dart';

String interviewLabel(BuildContext context, DateTime? date) {
  if (date == null) return 'No interview scheduled';
  final labels = MaterialLocalizations.of(context);
  return 'Interview: ${labels.formatMediumDate(date)} at ${TimeOfDay.fromDateTime(date).format(context)}';
}

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.actions,
    this.tracking = false,
  });
  final SearchableJob job;
  final List<Widget> actions;
  final bool tracking;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            job.heading,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(job.details),
          if (tracking)
            Text(
              job.isAi ? 'AI Careers' : 'Software Jobs',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${job.isAi ? 'Country' : 'Location'}: ${job.location}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${job.isAi ? 'Predicted Monthly Salary' : 'Salary'}: ${job.salary}',
                ),
              ),
            ],
          ),
          if (job.isSaved) ...[
            const SizedBox(height: 8),
            Text(interviewLabel(context, job.interviewDate)),
          ],
          if (tracking) Text(job.confidenceLevel ?? 'Decently confident'),
          Wrap(spacing: 8, runSpacing: 4, children: actions),
        ],
      ),
    ),
  );
}
