import 'package:flutter/material.dart';

import '../models/practice.dart';
import '../notifications/local_notifications.dart';

class PracticeFields extends StatelessWidget {
  const PracticeFields({
    super.key,
    required this.interview,
    required this.value,
    required this.onChanged,
  });
  final DateTime interview;
  final PracticeSettings? value;
  final ValueChanged<PracticeSettings?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final settings = value ?? const PracticeSettings();
    final time = TimeOfDay(hour: settings.hour, minute: settings.minute);
    final sessions = settings.sessions(interview, DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Practice reminders'),
          value: value != null,
          onChanged: onChanged == null
              ? null
              : (enabled) async {
                  if (enabled && !await requestNotificationPermission()) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enable notifications in device settings for practice reminders.',
                          ),
                        ),
                      );
                    }
                    return;
                  }
                  if (context.mounted) onChanged!(enabled ? settings : null);
                },
        ),
        if (value != null) ...[
          TextButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text('Practice at ${time.format(context)}'),
            onPressed: onChanged == null
                ? null
                : () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: time,
                    );
                    if (context.mounted && picked != null) {
                      onChanged!(
                        PracticeSettings(
                          hour: picked.hour,
                          minute: picked.minute,
                          frequency: settings.frequency,
                        ),
                      );
                    }
                  },
          ),
          DropdownButtonFormField<PracticeFrequency>(
            initialValue: settings.frequency,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Practice frequency'),
            items: [
              for (final f in PracticeFrequency.values)
                DropdownMenuItem(value: f, child: Text(f.label)),
            ],
            onChanged: onChanged == null
                ? null
                : (f) => onChanged!(
                    PracticeSettings(
                      hour: time.hour,
                      minute: time.minute,
                      frequency: f!,
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          if (sessions.isEmpty)
            const Text(
              'No practice times available. Choose an earlier time or a later interview.',
            ),
          for (final session in sessions)
            Text(
              '${MaterialLocalizations.of(context).formatMediumDate(session.when)} · ${session.activity}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ],
    );
  }
}
