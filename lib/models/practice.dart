enum PracticeFrequency {
  recommended('Recommended', [7, 5, 3, 2, 1]),
  daily('Daily in the final week', [7, 6, 5, 4, 3, 2, 1]),
  alternate('Every other day', [7, 5, 3, 1]),
  once('Day before only', [1]);

  const PracticeFrequency(this.label, this.days);
  final String label;
  final List<int> days;
}

class PracticeSettings {
  const PracticeSettings({
    this.hour = 18,
    this.minute = 0,
    this.frequency = PracticeFrequency.recommended,
  });
  final int hour;
  final int minute;
  final PracticeFrequency frequency;

  Map<String, dynamic> toMap() => {
    'hour': hour,
    'minute': minute,
    'frequency': frequency.name,
  };

  static PracticeSettings? read(dynamic data) {
    if (data is! Map) return null;
    final hour = data['hour'], minute = data['minute'];
    if (hour is! int ||
        hour < 0 ||
        hour > 23 ||
        minute is! int ||
        minute < 0 ||
        minute > 59) {
      return null;
    }
    return PracticeSettings(
      hour: hour,
      minute: minute,
      frequency: PracticeFrequency.values.firstWhere(
        (f) => f.name == data['frequency'],
        orElse: () => PracticeFrequency.recommended,
      ),
    );
  }

  static const _activities = {
    7: 'Research the company and role',
    6: 'Prepare a short introduction',
    5: 'Match your experience to the job description',
    4: 'Prepare questions for the interviewer',
    3: 'Practice a behavioral answer using STAR',
    2: 'Practice role-specific questions',
    1: 'Run a mock interview',
  };

  List<({DateTime when, String activity})> sessions(
    DateTime interview,
    DateTime now,
  ) {
    final date = interview.toLocal();
    final result = <({DateTime when, String activity})>[];
    for (final day in frequency.days) {
      final when = DateTime(
        date.year,
        date.month,
        date.day - day,
        hour,
        minute,
      );
      if (when.isAfter(now) && when.isBefore(date)) {
        result.add((when: when, activity: _activities[day]!));
      }
    }
    if (result.isEmpty) {
      final today = DateTime(date.year, date.month, date.day, hour, minute);
      if (today.isAfter(now) &&
          !today.add(const Duration(hours: 1)).isAfter(date)) {
        result.add((when: today, activity: 'Review your key talking points'));
      }
    }
    return result;
  }
}
