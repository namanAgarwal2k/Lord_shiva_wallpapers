import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shiv_wallpaper/new/notification_schedule.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationScheduler {
  LocalNotificationScheduler._();

  static final LocalNotificationScheduler instance =
      LocalNotificationScheduler._();

  static const int mondayReminderId = 1001;
  static const int inactivityNudgeId = 1002;
  static const int postEngagementFollowUpId = 1003;

  static const String mondayPayload = 'monday_somwar';
  static const String inactivityPayload = 'inactivity_nudge';
  static const String postEngagementPayload = 'post_engagement';

  static const String _channelId = 'retention_reminders';
  static const String _channelName = 'Wallpaper reminders';
  static const String _channelDescription =
      'Timely Lord Shiva wallpaper reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initializeFuture;

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  Future<void> initialize() {
    return _initializeFuture ??= _initializeInternal();
  }

  Future<void> _initializeInternal() async {
    await _configureLocalTimeZone();
    await requestPermissions();
    await scheduleWeeklyMondayReminder();
    await scheduleInactivityNudge();
  }

  Future<void> requestPermissions() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await Permission.notification.request();
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestPermission();
      } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
      }
    } catch (error) {
      debugPrint('Notification permission request failed: $error');
    }
  }

  Future<void> onAppOpened() async {
    try {
      await initialize();
      await scheduleInactivityNudge();
    } catch (error) {
      debugPrint('Unable to refresh inactivity reminder: $error');
    }
  }

  Future<void> scheduleWeeklyMondayReminder() async {
    await _configureLocalTimeZone();
    final scheduled = nextMondayMorning(tz.TZDateTime.now(tz.local));
    await _zonedSchedule(
      id: mondayReminderId,
      title: 'Har Har Mahadev',
      body:
          'It is Somwar. Open the app and check out a Lord Shiva wallpaper for the week.',
      scheduledDate: scheduled,
      payload: mondayPayload,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> scheduleInactivityNudge() async {
    await _configureLocalTimeZone();
    await _plugin.cancel(inactivityNudgeId);
    final scheduled = inactivityNudgeTime(tz.TZDateTime.now(tz.local));
    await _zonedSchedule(
      id: inactivityNudgeId,
      title: 'Jai Bholenath',
      body:
          'It has been a few days. Come back and browse a fresh Lord Shiva wallpaper.',
      scheduledDate: scheduled,
      payload: inactivityPayload,
    );
  }

  Future<void> schedulePostEngagementFollowUp() async {
    try {
      await initialize();
      await _plugin.cancel(postEngagementFollowUpId);
      final scheduled = postEngagementFollowUpTime(tz.TZDateTime.now(tz.local));
      await _zonedSchedule(
        id: postEngagementFollowUpId,
        title: 'A fresh darshan awaits',
        body:
            'You saved a wallpaper a few days ago. Open the app for a new Lord Shiva wallpaper.',
        scheduledDate: scheduled,
        payload: postEngagementPayload,
      );
    } catch (error) {
      debugPrint('Unable to schedule wallpaper follow-up: $error');
    }
  }

  Future<void> _configureLocalTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (error) {
      debugPrint('Falling back to UTC for reminder scheduling: $error');
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> _zonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_notification',
      ),
      iOS: IOSNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        payload: payload,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } catch (error) {
      debugPrint('Exact reminder schedule failed, retrying inexact: $error');
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        payload: payload,
        androidAllowWhileIdle: false,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    }
  }
}
