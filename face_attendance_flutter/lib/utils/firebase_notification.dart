import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzData;

class FireBaseNotification {
  final _firebaseMessaging = FirebaseMessaging.instance;

  /// ----------------- PERMISSION -----------------
  Future<void> requestNotificationPermission() async {
    PermissionStatus status = await Permission.notification.status;

    if (status.isGranted) {
      print("✅ Notification permission already granted!");
      return;
    } else {
      PermissionStatus newStatus = await Permission.notification.request();
      if (newStatus.isGranted) {
        print("✅ Notification permission granted!");
      } else {
        print("❌ Notification permission denied.");
      }
    }
  }

  /// ----------------- TOPIC SUBSCRIBE -----------------
  Future<void> subscribeToTopic(String topic) async {
    try {
      print("Subscribing to $topic");
      await _firebaseMessaging
          .subscribeToTopic(topic)
          .timeout(const Duration(seconds: 5));
      print("Subscribed to $topic");
    } catch (e) {
      print("Failed to subscribe to $topic: $e");
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      print("UnSubscribing from $topic");
      await _firebaseMessaging
          .unsubscribeFromTopic(topic)
          .timeout(const Duration(seconds: 5));
      print("Unsubscribed from $topic");
    } catch (e) {
      print("Failed to Unsubscribe from $topic: $e");
    }
  }

  /// ----------------- FCM TOKEN -----------------
  Future<String?> getFcmToken() async {
    final token = await _firebaseMessaging.getToken();
    print("Fcm Token $token");
    return token;
  }

  /// ----------------- LOCAL NOTIFICATIONS SETUP -----------------
  final _androidChannel = const AndroidNotificationChannel(
    'channel_id',
    'Channel Name',
    importance: Importance.high,
  );

  final _locationNotification = FlutterLocalNotificationsPlugin();

  void handleMessage(RemoteMessage? message) {
    if (message == null) return;
  }

  Future<void> initLocalNotification() async {
    tzData.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();

    const settings = InitializationSettings(android: android, iOS: iOS);

    await _locationNotification.initialize(settings);
    await _locationNotification
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);
  }

  Future<void> initPushNotification() async {
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.instance.getInitialMessage().then(handleMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;

      _locationNotification.show(
        notification.hashCode,
        notification.title ?? '',
        notification.body ?? '',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: jsonEncode(message.data),
      );
    });
  }

  Future<void> scheduleDailyAlarmNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay timeOfDay,
  }) async {
    final now = DateTime.now();

    // First occurrence today
    DateTime scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      timeOfDay.hour,
      timeOfDay.minute,
    );

    // If the time has already passed today, schedule for tomorrow
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _locationNotification.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(presentSound: true),
      ),
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // repeats daily
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    print("⏰ Daily alarm scheduled for $scheduledTime");
  }

  Future<void> stopAlarmNotification(int id) async {
    try{
      await _locationNotification.cancel(id);
      print("🛑 Alarm with ID $id has been cancelled");
    }
    catch(e){
      print("🛑 No Alaram Found");
    }
  }


  /// ----------------- INIT ALL -----------------
  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();
    await initLocalNotification();
    initPushNotification();
  }
}
