import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../constants.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _dailyId = 91001;

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: android);
    try {
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (e, st) {
      debugPrint('NotificationService init failed: $e\n$st');
    }
  }

  Future<void> cancelDailyReminder() async {
    await _plugin.cancel(_dailyId);
  }

  /// Schedules a repeating local notification at [hour]:[minute] (uses [tz.local] from main()).
  Future<void> scheduleDailyStudyReminder({required int hour, required int minute, String subjectHint = 'your next subject'}) async {
    if (!_initialized) await init();
    final android = AndroidNotificationDetails(
      'studybeast_daily',
      'Study reminders',
      channelDescription: 'Daily study streak reminders',
      importance: Importance.high,
      priority: Priority.high,
    );
    final details = NotificationDetails(android: android);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        _dailyId,
        kAppName,
        '🔥 Don\'t break your streak! Time to study $subjectHint',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.wallClockTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e, st) {
      debugPrint('scheduleDailyStudyReminder failed: $e\n$st');
    }
  }

  Future<void> showExamSoon({required String examName, required int days}) async {
    if (!_initialized) await init();
    const android = AndroidNotificationDetails('studybeast_exam', 'Exam alerts', importance: Importance.high, priority: Priority.high);
    await _plugin.show(
      _dailyId + 2,
      kAppName,
      '⚠️ $examName is in $days days! Quiz yourself now',
      const NotificationDetails(android: android),
    );
  }
}
