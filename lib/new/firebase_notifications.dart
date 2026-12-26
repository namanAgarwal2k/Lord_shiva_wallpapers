import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shiv_wallpaper/main.dart';
import 'package:shiv_wallpaper/new/local_notification_scheduler.dart';

import 'notification.dart';

const String kAllUsersTopic = 'all_users';

Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print('title: ${message.notification?.title}');
  print('body: ${message.notification?.body}');
  print('data: ${message.data['imageUrl']}');
}

void handleMessage(RemoteMessage? message) {
  if (message == null) return;
  if (message.data['imageUrl'] != null) {
    navigatorKey.currentState!.canPop()
        ? navigatorKey.currentState?.popAndPushNamed(NotificationScreen.route,
            arguments: message.data['imageUrl'])
        : navigatorKey.currentState?.pushNamed(NotificationScreen.route,
            arguments: message.data['imageUrl']);
  }
}

void handleLocalNotificationTap(String? payload) {
  if (payload == null || payload.isEmpty) {
    return;
  }
  if (payload.startsWith('http')) {
    navigatorKey.currentState!.canPop()
        ? navigatorKey.currentState
            ?.popAndPushNamed(NotificationScreen.route, arguments: payload)
        : navigatorKey.currentState
            ?.pushNamed(NotificationScreen.route, arguments: payload);
  }
}

//for apple
Future initPushNotifications() async {
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    sound: true,
    badge: true,
  );
  FirebaseMessaging.instance.getInitialMessage().then(handleMessage);
  FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
  FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  FirebaseMessaging.onMessage.listen((message) {
    LocalNotificationService.createAndDisplayNotification(message);
  });
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    await LocalNotificationService.initializeLocal();
    try {
      await _firebaseMessaging.requestPermission();
    } catch (error) {
      debugPrint('Firebase messaging permission request failed: $error');
    }

    try {
      final fCMToken = await _firebaseMessaging.getToken();
      print('Token:$fCMToken');
    } catch (error) {
      debugPrint('Unable to fetch FCM token: $error');
    }

    try {
      await initPushNotifications();
    } catch (error) {
      debugPrint('Unable to initialize push notifications: $error');
    }

    try {
      await _firebaseMessaging.subscribeToTopic(kAllUsersTopic);
    } catch (error) {
      debugPrint('Unable to subscribe to $kAllUsersTopic: $error');
    }

    try {
      await LocalNotificationScheduler.instance.initialize();
    } catch (error) {
      debugPrint('Unable to initialize local reminders: $error');
    }
  }
}

class LocalNotificationService {
  static FlutterLocalNotificationsPlugin get _notificationsPlugin =>
      LocalNotificationScheduler.instance.plugin;

  static Future<void> initializeLocal() async {
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: AndroidInitializationSettings("@drawable/ic_notification"),
      iOS: IOSInitializationSettings(),
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onSelectNotification: (String? payload) async {
        print("onSelectNotification");
        handleLocalNotificationTap(payload);
      },
    );

    final launchDetails =
        await _notificationsPlugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      handleLocalNotificationTap(launchDetails?.payload);
    }
  }

  static void createAndDisplayNotification(RemoteMessage message) async {
    try {
      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      const NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          "push_notification_app",
          "push_notification_app",
          importance: Importance.max,
          priority: Priority.high,
        ),
      );

      await _notificationsPlugin.show(
        id,
        message.notification?.title,
        message.notification?.body,
        notificationDetails,
        payload: message.data['imageUrl'],
      );
    } on Exception catch (e) {
      print(e);
    }
  }
}
