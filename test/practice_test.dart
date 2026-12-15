import 'package:awesomejobs/notifications/practice_reminders.dart';
import 'package:awesomejobs/models/practice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const settings = PracticeSettings();
  final date = DateTime(2027, 1, 3, 11);
  test('recommended sessions cross the year boundary in local time', () {
    final sessions = settings.sessions(date, DateTime(2026, 12, 20));
    expect(sessions.map((s) => s.when), [
      for (final d in [7, 5, 3, 2, 1]) DateTime(2027, 1, 3 - d, 18),
    ]);
    expect(sessions.last.activity, 'Run a mock interview');
  });
  test('skip elapsed slots and past interviews', () {
    expect(settings.sessions(date, DateTime(2027, 1, 1, 18)), hasLength(1));
    expect(settings.sessions(date, date), isEmpty);
  });
  test('short notice review leaves at least one hour', () {
    const early = PracticeSettings(hour: 10);
    expect(
      early.sessions(date, DateTime(2027, 1, 3, 9)).single.when,
      DateTime(2027, 1, 3, 10),
    );
    expect(
      early.sessions(
        date.subtract(const Duration(minutes: 1)),
        DateTime(2027, 1, 3, 9),
      ),
      isEmpty,
    );
  });
  test('preferences round trip and legacy records default to off', () {
    expect(PracticeSettings.read(null), isNull);
    for (final f in PracticeFrequency.values) {
      final saved = PracticeSettings(frequency: f, minute: 15);
      final restored = PracticeSettings.read(saved.toMap())!;
      expect(
        restored.sessions(date, DateTime(2026, 12, 20)),
        hasLength(f.days.length),
      );
      expect(restored.minute, 15);
    }
  });
  test(
    'replace stale practice reminders without touching unrelated alerts',
    () {
      final changes = practiceChanges(
        {
          1: 'practice/old',
          2: 'practice/keep',
          3: 'practice/keep',
          4: null,
          5: 'birthday',
        },
        ['practice/keep', 'practice/new'],
      );
      expect(changes.cancel, {1, 3});
      expect(changes.add, {'practice/new'});
    },
  );
}
