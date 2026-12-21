import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_service.dart';

/// One notification to schedule: either at the waqt time itself or an
/// advance reminder [advanceMinutes] before it.
class ScheduledReminder {
  final int id;
  final Waqt waqt;
  final DateTime time;
  final bool isAdvance;
  final int advanceMinutes;
  const ScheduledReminder({
    required this.id,
    required this.waqt,
    required this.time,
    required this.isAdvance,
    required this.advanceMinutes,
  });
}

/// Pure scheduling logic (unit-tested, no plugin dependency).
class ReminderPlanner {
  /// Builds the list of future reminders for [days] (today first).
  /// Disabled waqts are excluded; sunrise is just another waqt here and is
  /// off by default in settings. Advance reminders are added when
  /// [advanceMinutes] > 0. Only times strictly after [now] are included.
  static List<ScheduledReminder> plan({
    required DateTime now,
    required List<DayPrayers> days,
    required bool masterEnabled,
    required Map<Waqt, bool> enabled,
    required int advanceMinutes,
  }) {
    if (!masterEnabled) return const [];
    final out = <ScheduledReminder>[];
    for (final day in days) {
      for (final waqt in Waqt.values) {
        if (!(enabled[waqt] ?? false)) continue;
        final t = day.times[waqt];
        if (t == null) continue;
        if (t.isAfter(now)) {
          out.add(
            ScheduledReminder(
              id: _id(day.date, waqt, false),
              waqt: waqt,
              time: t,
              isAdvance: false,
              advanceMinutes: 0,
            ),
          );
        }
        if (advanceMinutes > 0) {
          final at = t.subtract(Duration(minutes: advanceMinutes));
          if (at.isAfter(now)) {
            out.add(
              ScheduledReminder(
                id: _id(day.date, waqt, true),
                waqt: waqt,
                time: at,
                isAdvance: true,
                advanceMinutes: advanceMinutes,
              ),
            );
          }
        }
      }
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  static int _id(DateTime date, Waqt waqt, bool advance) {
    final daysSinceEpoch =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return daysSinceEpoch * 20 + waqt.index * 2 + (advance ? 1 : 0);
  }
}

class ExtraReminder {
  final int id;
  final DateTime time;
  final String title;
  final String body;
  const ExtraReminder({
    required this.id,
    required this.time,
    required this.title,
    required this.body,
  });
}

/// Thin wrapper around flutter_local_notifications. No-op on web.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get supported => !kIsWeb;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    if (!supported || _initialized) return;
    tzdata.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool?> notificationsEnabled() async {
    if (!supported) return null;
    await init();
    return _android?.areNotificationsEnabled();
  }

  Future<bool?> requestNotificationPermission() async {
    if (!supported) return null;
    await init();
    return _android?.requestNotificationsPermission();
  }

  Future<bool?> canScheduleExact() async {
    if (!supported) return null;
    await init();
    return _android?.canScheduleExactNotifications();
  }

  Future<bool?> requestExactAlarmPermission() async {
    if (!supported) return null;
    await init();
    return _android?.requestExactAlarmsPermission();
  }

  NotificationDetails _details({
    required bool bangla,
    required bool sound,
    required bool vibration,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_times',
        bangla ? 'নামাজের সময়' : 'Prayer Times',
        channelDescription: bangla
            ? 'নামাজের ওয়াক্ত ও আগাম reminder'
            : 'Prayer time and advance reminders',
        importance: Importance.high,
        priority: Priority.high,
        playSound: sound,
        enableVibration: vibration,
        category: AndroidNotificationCategory.reminder,
      ),
    );
  }

  /// Cancels everything previously scheduled and schedules [reminders].
  /// Returns how many were scheduled.
  Future<int> scheduleAll(
    List<ScheduledReminder> reminders, {
    required bool bangla,
    required bool sound,
    required bool vibration,
    required String Function(Waqt waqt) waqtName,
    required String Function(DateTime t) formatTime,
    List<ExtraReminder> extras = const [],
  }) async {
    if (!supported) return 0;
    await init();
    await _plugin.cancelAll();
    final exact = await canScheduleExact() ?? false;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    var count = 0;
    for (final r in reminders) {
      final name = waqtName(r.waqt);
      final title = r.isAdvance
          ? (bangla
                ? '$name নামাজের আর ${PrayerService.toBanglaDigits(r.advanceMinutes.toString())} মিনিট বাকি'
                : '$name prayer in ${r.advanceMinutes} minutes')
          : (bangla ? '$name নামাজের সময় হয়েছে' : 'Time for $name prayer');
      final body = bangla
          ? '$name: ${formatTime(r.isAdvance ? r.time.add(Duration(minutes: r.advanceMinutes)) : r.time)}'
          : '$name at ${formatTime(r.isAdvance ? r.time.add(Duration(minutes: r.advanceMinutes)) : r.time)}';
      await _plugin.zonedSchedule(
        id: r.id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(r.time, tz.local),
        notificationDetails: _details(
          bangla: bangla,
          sound: sound,
          vibration: vibration,
        ),
        androidScheduleMode: mode,
      );
      count++;
    }
    for (final e in extras) {
      await _plugin.zonedSchedule(
        id: e.id,
        title: e.title,
        body: e.body,
        scheduledDate: tz.TZDateTime.from(e.time, tz.local),
        notificationDetails: _details(
          bangla: bangla,
          sound: sound,
          vibration: vibration,
        ),
        androidScheduleMode: mode,
      );
      count++;
    }
    return count;
  }

  Future<void> showTest({
    required bool bangla,
    required bool sound,
    required bool vibration,
  }) async {
    if (!supported) return;
    await init();
    await _plugin.show(
      id: 999001,
      title: bangla ? 'ফালাহ — টেস্ট নোটিফিকেশন' : 'Falah — Test notification',
      body: bangla
          ? 'নোটিফিকেশন ঠিকমতো কাজ করছে।'
          : 'Notifications are working.',
      notificationDetails: _details(
        bangla: bangla,
        sound: sound,
        vibration: vibration,
      ),
    );
  }
}
