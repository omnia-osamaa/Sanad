import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/injection.dart';
import '../../../core/settings/settings_cubit.dart';
import '../domain/medicine.dart';

/// Daily medicine reminders & 15-minute snooze using local notifications.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final name = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(name));
      } catch (_) {
        // Falls back to UTC if the device time zone is not recognised.
      }
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
    } catch (_) {}
  }

  Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {}
  }

  bool get _isArabic =>
      sl.isRegistered<SettingsCubit>() && sl<SettingsCubit>().state.isArabic;

  NotificationDetails get _details => NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminders',
          _isArabic ? 'تذكيرات الأدوية' : 'Medicine reminders',
          channelDescription: _isArabic
              ? 'تذكيرات يومية لأخذ أدويتك في موعدها'
              : 'Daily reminders to take your medicine',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );

  Future<void> scheduleDaily(Medicine m) async {
    try {
      await cancelAllFor(m);
      final doses = m.schedule;
      final now = tz.TZDateTime.now(tz.local);
      final isAr = _isArabic;

      for (var i = 0; i < doses.length && i < 10; i++) {
        final dose = doses[i];
        final timeStr = dose.formatLabel(isArabic: isAr);
        var when = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          dose.hour,
          dose.minute,
        );
        if (when.isBefore(now)) {
          when = when.add(const Duration(days: 1));
        }

        await _plugin.zonedSchedule(
          m.notificationIdForDose(i),
          isAr ? 'حان موعد ${m.name}' : 'Time for ${m.name}',
          isAr
              ? (m.note.isEmpty
                  ? 'الموعد: $timeStr'
                  : '${m.note} • $timeStr')
              : (m.note.isEmpty
                  ? 'Scheduled for $timeStr'
                  : '${m.note} • $timeStr'),
          when,
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (_) {}
  }

  Future<void> scheduleSnooze(
    Medicine m, {
    Duration delay = const Duration(minutes: 15),
  }) async {
    try {
      final isAr = _isArabic;
      final when = tz.TZDateTime.now(tz.local).add(delay);
      await _plugin.zonedSchedule(
        m.snoozeNotificationId,
        isAr ? 'تذكير: ${m.name}' : 'Reminder: ${m.name}',
        isAr
            ? (m.note.isEmpty
                ? 'هل أخذت الدواء؟'
                : '${m.note} — هل أخذته؟')
            : (m.note.isEmpty
                ? 'Did you take your medicine yet?'
                : '${m.note} — Did you take it yet?'),
        when,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelSnooze(Medicine m) async {
    try {
      await _plugin.cancel(m.snoozeNotificationId);
    } catch (_) {}
  }

  Future<void> cancelAllFor(Medicine m) async {
    try {
      // Cancel legacy single ID + up to 10 daily dose IDs + snooze ID.
      await _plugin.cancel(m.id);
      for (var i = 0; i < 10; i++) {
        await _plugin.cancel(m.notificationIdForDose(i));
      }
      await _plugin.cancel(m.snoozeNotificationId);
    } catch (_) {}
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }
}
