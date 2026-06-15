import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('ic_launcher');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          print("Notification clicked");
        },
      );

      if (Platform.isAndroid) {
        final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

        // សុំការអនុញ្ញាតសម្រាប់ Android 13+
        await androidPlugin?.requestNotificationsPermission();

        // បង្កើត Channel ថ្មីជាមួយ Priority ខ្ពស់បំផុត
        const AndroidNotificationChannel channel = AndroidNotificationChannel(
          'driving_exam_channel_v2', // ប្ដូរ ID ថ្មី
          'ការជូនដំណឹងការប្រលង',
          description: 'ឆានែលសម្រាប់ការបង្ហាញលទ្ធផលប្រលង',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );

        await androidPlugin?.createNotificationChannel(channel);
      }
    } catch (e) {
      print("Error Init Notification: $e");
    }
  }

  static Future<void> showNotification({
    int id = 0,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'driving_exam_channel_v2',
      'ការជូនដំណឹងការប្រលង',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_launcher',
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true, // បង្ហាញលើអេក្រង់សូម្បីតែពេលចាក់សោ
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notificationsPlugin.show(id, title, body, details);
  }
}
