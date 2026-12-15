import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/interview.dart';
import 'local_notifications.dart';

const _prefix = 'practice/';

void watchPracticeReminders() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  StreamSubscription<List<Interview>>? subscription;
  Future<void> queue = Future.value();
  void report(Object error) => debugPrint('Practice reminders: $error');
  void update(String? uid, List<Interview> interviews) {
    queue = queue.then((_) => _sync(uid, interviews)).catchError(report);
  }

  FirebaseAuth.instance
      .authStateChanges()
      .asyncMap((user) async {
        await subscription?.cancel();
        if (user == null) {
          update(null, []);
        } else {
          subscription = InterviewRepository().watch().listen(
            (items) => update(user.uid, items),
            onError: report,
          );
        }
      })
      .listen((_) {}, onError: report);
}

Future<void> _sync(String? uid, List<Interview> interviews) async {
  final now = DateTime.now();
  final desired = <String, ({DateTime when, String title, String body})>{};
  for (final item in interviews) {
    final settings = item.practice;
    if (settings == null) continue;
    for (final session in settings.sessions(item.startsAt, now)) {
      final title = 'Practice for ${item.company}';
      final body = '${session.activity} · ${item.role}';
      final key =
          _prefix +
          jsonEncode([
            uid,
            item.id,
            session.when.millisecondsSinceEpoch,
            title,
            body,
          ]);
      desired[key] = (when: session.when, title: title, body: body);
    }
  }
  final pending = await pendingReminders();
  final used = pending.map((p) => p.id).toSet();
  final changes = practiceChanges({
    for (final request in pending) request.id: request.payload,
  }, desired.keys);
  for (final id in changes.cancel) {
    await cancelReminder(id);
  }
  // Reserve a separate range from birthday and job appointment reminders.
  var id = 1000000000;
  for (final key in changes.add) {
    while (used.contains(id)) {
      id++;
    }
    final reminder = desired[key]!;
    if (!reminder.when.isAfter(DateTime.now())) continue;
    await scheduleReminder(
      id: id++,
      kind: NotificationKind.practice,
      when: reminder.when,
      title: reminder.title,
      body: reminder.body,
      payload: key,
    );
  }
}

({Set<int> cancel, Set<String> add}) practiceChanges(
  Map<int, String?> pending,
  Iterable<String> desired,
) {
  final add = desired.toSet();
  final cancel = <int>{};
  for (final entry in pending.entries) {
    final key = entry.value;
    if (key != null && key.startsWith(_prefix) && !add.remove(key)) {
      cancel.add(entry.key);
    }
  }
  return (cancel: cancel, add: add);
}
