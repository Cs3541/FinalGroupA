import './local_notifications.dart';
import '../presenters/auth_presenter.dart';

final AuthPresenter _presenter = AuthPresenter();

Future<void> scheduleAllNotifications() async {
    final info = await _presenter.getAccountInfo();
    final timed = [
    if (info != null)
    (id: 2001, kind: NotificationKind.birday, when: info.birthday,
    title: "Happy Birthday!", body: "Congrats on making another lap around the sun!"),
    ];
      for (final n in timed) {
    if (!n.when.isAfter(DateTime.now())) continue; // skip times already passed
    await scheduleReminder(
      id: n.id, kind: n.kind, when: n.when, title: n.title, body: n.body,
    );
  }
}

// this is where all of our time-based logs will live
