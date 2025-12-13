import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    await _requestNotificationPermissions();

    FirebaseMessaging.onMessage.listen(showFromRemoteMessage);
    _initialized = true;
  }

  Future<void> scheduleDailyReminder() async {
    await _plugin.cancel(100);

    AndroidScheduleMode mode = AndroidScheduleMode.inexactAllowWhileIdle;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final granted = await androidPlugin.requestExactAlarmsPermission();
      if (granted == true) {
        mode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder',
        'Daily Reminder',
        channelDescription: 'Daily reminder to open the app.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );

    try {
      await _plugin.periodicallyShow(
        100,
        'Random recipe of the day',
        'Open The Meal to check out today\'s random recipe.',
        RepeatInterval.daily,
        details,
        androidScheduleMode: mode,
      );
    } catch (_) {
      if (mode == AndroidScheduleMode.exactAllowWhileIdle) {
        await _plugin.periodicallyShow(
          100,
          'Random recipe of the day',
          'Open The Meal to check out today\'s random recipe.',
          RepeatInterval.daily,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } else {
        rethrow;
      }
    }
  }

  Future<void> showFromRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final android = message.notification?.android;
    final androidDetails = AndroidNotificationDetails(
      android?.channelId ?? 'fcm_default',
      android?.channelId ?? 'Push Messages',
      channelDescription: android?.channelId ?? 'Messages from Firebase',
      importance: Importance.high,
      priority: Priority.high,
      icon: android?.smallIcon ?? '@mipmap/ic_launcher',
    );

    await _plugin.show(
      notification.hashCode,
      notification.title ?? 'The Meal',
      notification.body ?? '',
      NotificationDetails(android: androidDetails),
      payload: message.data['mealId'] as String?,
    );
  }

  Future<void> _requestNotificationPermissions() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: false,
      provisional: false,
      carPlay: false,
      criticalAlert: false,
    );
  }
}

