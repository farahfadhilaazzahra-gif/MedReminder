import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
static final FlutterLocalNotificationsPlugin _plugin =
FlutterLocalNotificationsPlugin();

static const String _channelId = 'medreminder_channel';
static const String _channelName = 'MedReminder';
static const String _channelDescription =
'Notifikasi pengingat waktu minum obat';

static const int _maxSafeNotificationId = 2000000000;

static const AndroidNotificationDetails _androidNotificationDetails =
AndroidNotificationDetails(
_channelId,
_channelName,
channelDescription: _channelDescription,
importance: Importance.max,
priority: Priority.high,
playSound: true,
enableVibration: true,
);

static const NotificationDetails _notificationDetails =
NotificationDetails(
android: _androidNotificationDetails,
);

static Future<void> init() async {
tz.initializeTimeZones();

tz.setLocalLocation(
  tz.getLocation('Asia/Makassar'),
);

const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

const settings = InitializationSettings(
  android: androidSettings,
);

await _plugin.initialize(settings);

final androidPlugin =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

await androidPlugin?.requestNotificationsPermission();

await androidPlugin?.requestExactAlarmsPermission();

}

static int _safeNotificationId(int id) {
int safeId = id % _maxSafeNotificationId;

if (safeId < 0) {
  safeId += _maxSafeNotificationId;
}

return safeId;

}

static int notificationId({
required int baseId,
required int scheduleIndex,
}) {
return _safeNotificationId(baseId + scheduleIndex);
}

static Future<void> scheduleNotification({
required int id,
required String title,
required String body,
required DateTime scheduledTime,
}) async {
final now = tz.TZDateTime.now(tz.local);

var scheduleDate = tz.TZDateTime.from(
  scheduledTime,
  tz.local,
);

if (!scheduleDate.isAfter(now)) {
  scheduleDate = scheduleDate.add(
    const Duration(days: 1),
  );
}

final safeId = _safeNotificationId(id);

await _plugin.zonedSchedule(
  safeId,
  title,
  body,
  scheduleDate,
  _notificationDetails,
  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
  matchDateTimeComponents: DateTimeComponents.time,
);

}

static Future<void> showInstantNotification({
required String title,
required String body,
}) async {
final id = _safeNotificationId(
DateTime.now().millisecondsSinceEpoch,
);

await _plugin.show(
  id,
  title,
  body,
  _notificationDetails,
);

}

static Future<void> cancelNotification(int id) async {
await _plugin.cancel(
_safeNotificationId(id),
);
}

static Future<void> cancelAll() async {
await _plugin.cancelAll();
}
}
