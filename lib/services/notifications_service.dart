import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/app_store.dart';
import '../models/reminder_settings.dart';

class NotificationsService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (kIsWeb) {
      _ready = false;
      return;
    }

    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: android);
    await _plugin.initialize(initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    _ready = true;
  }

  bool get supportsNotifications => _ready;

  Future<void> rescheduleFromStore(AppStore store) async {
    if (!_ready) return;
    await scheduleReminders(store.reminders);
  }

  Future<void> scheduleReminders(ReminderSettings settings) async {
    if (!_ready) return;
    await _plugin.cancelAll();

    if (!settings.enabled) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'waterin_reminders',
        'Hydration reminders',
        channelDescription: 'Reminders to drink water throughout the day',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );

    final now = tz.TZDateTime.now(tz.local);
    final start = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      settings.startHour,
    );
    final end = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      settings.endHour,
    );

    tz.TZDateTime first = now.isBefore(start) ? start : now.add(const Duration(minutes: 1));
    if (first.isAfter(end)) {
      first = start.add(const Duration(days: 1));
    }

    final interval = Duration(minutes: settings.intervalMinutes);
    final scheduleTimes = <tz.TZDateTime>[];

    tz.TZDateTime t = first;
    while (scheduleTimes.length < 20) {
      final windowStart = tz.TZDateTime(tz.local, t.year, t.month, t.day, settings.startHour);
      final windowEnd = tz.TZDateTime(tz.local, t.year, t.month, t.day, settings.endHour);
      if (t.isAfter(windowEnd)) {
        t = windowStart.add(const Duration(days: 1));
        continue;
      }
      if (t.isBefore(windowStart)) {
        t = windowStart;
      }
      scheduleTimes.add(t);
      t = t.add(interval);
    }

    for (var i = 0; i < scheduleTimes.length; i++) {
      await _plugin.zonedSchedule(
        1000 + i,
        'Time to hydrate',
        'Drink a glass of water to stay on track.',
        scheduleTimes[i],
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }
}

