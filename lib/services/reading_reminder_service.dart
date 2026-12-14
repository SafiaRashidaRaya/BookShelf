import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class ReadingReminderService {
  ReadingReminderService._();
  static final instance = ReadingReminderService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone));
    } catch (_) {
      // Fallback untuk perangkat yang tidak mengekspos nama zona waktu.
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<bool> scheduleDaily({required int hour, required int minute}) async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? true;
    if (!granted) return false;
    await _plugin.cancel(7301);
    var scheduled = tz.TZDateTime.now(tz.local);
    scheduled = tz.TZDateTime(tz.local, scheduled.year, scheduled.month, scheduled.day, hour, minute);
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.local))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      7301,
      'Waktunya membaca! 📚',
      'Luangkan beberapa menit untuk melanjutkan bukumu hari ini.',
      scheduled,
      const NotificationDetails(android: AndroidNotificationDetails(
        'reading_reminder', 'Pengingat membaca',
        channelDescription: 'Pengingat harian untuk kebiasaan membaca',
        importance: Importance.high, priority: Priority.high,
      )),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    return true;
  }

  Future<void> cancel() async { await initialize(); await _plugin.cancel(7301); }
}
