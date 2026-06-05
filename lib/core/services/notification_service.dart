import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Function(String)? _onNotificationTap;

  static void setOnNotificationTap(Function(String) callback) {
    _onNotificationTap = callback;
  }

  Future<void> init() async {
    if (kIsWeb) {
      debugPrint("Notifications not supported/needed on web platform.");
      return;
    }

    try {
      // 1. Initialize timezone database
      tz.initializeTimeZones();
      
      try {
        tz.setLocalLocation(tz.local);
      } catch (e) {
        debugPrint("Could not set local timezone partition, falling back: $e");
        tz.setLocalLocation(tz.UTC);
      }

      // 2. Setup initialization settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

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
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            _onNotificationTap?.call(payload);
          }
        },
      );
      debugPrint("Local notification service initialized successfully.");
    } catch (e) {
      debugPrint("Failed to initialize notification service: $e");
    }
  }

  /// Schedule a daily medication alert
  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required String timeString,
    required String payload,
  }) async {
    if (kIsWeb) return;

    try {
      final parsed = _parseTime(timeString);
      final hour = parsed['hour']!;
      final minute = parsed['minute']!;

      final scheduledDate = _nextInstanceOfTime(hour, minute);

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'medication_reminders_channel',
        'Medication Reminders',
        channelDescription: 'Daily alerts to take your prescribed medicine.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
      debugPrint("Scheduled daily notification ID $id at $timeString ($hour:$minute)");
    } catch (e) {
      debugPrint("Failed to schedule daily notification ID $id: $e");
    }
  }

  /// Triggers a test notification 5 seconds from now
  Future<void> triggerTestNotification({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    if (kIsWeb) {
      debugPrint("[TEST WEB NOTIFICATION] Title: $title, Body: $body, Payload: $payload");
      return;
    }

    try {
      final tz.TZDateTime scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'medication_test_channel',
        'Test Reminders',
        channelDescription: 'Channel for verifying notification alerts.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
      debugPrint("Scheduled test notification ID $id in 5 seconds");
    } catch (e) {
      debugPrint("Failed to trigger test notification $id: $e");
    }
  }

  /// Cancels a specific notification by ID
  Future<void> cancelNotification(int id) async {
    if (kIsWeb) return;
    try {
      await _notificationsPlugin.cancel(id);
      debugPrint("Cancelled notification ID: $id");
    } catch (e) {
      debugPrint("Failed to cancel notification: $e");
    }
  }

  /// Helper to get the correct next daily alert instance
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    try {
      final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
      tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
      return scheduledDate;
    } catch (e) {
      // Fallback
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
      return tz.TZDateTime.from(scheduledDate, tz.UTC);
    }
  }

  /// Parses strings like "08:00 AM" or "14:00" into hour/minute map
  Map<String, int> _parseTime(String timeStr) {
    final clean = timeStr.trim().toUpperCase();
    final parts = clean.split(' ');
    
    final timeParts = parts[0].split(':');
    int hour = int.parse(timeParts[0]);
    int minute = int.parse(timeParts[1]);

    if (parts.length > 1) {
      final amPm = parts[1];
      if (amPm == 'PM' && hour < 12) {
        hour += 12;
      } else if (amPm == 'AM' && hour == 12) {
        hour = 0;
      }
    }
    return {'hour': hour, 'minute': minute};
  }
}
