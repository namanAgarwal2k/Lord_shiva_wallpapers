import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

const somwarTask = 'somwar_auto_wallpaper';
const festivalTask = 'festival_auto_wallpaper';

@pragma('vm:entry-point')
void autoWallpaperCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final notifications = FlutterLocalNotificationsPlugin();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await notifications.initialize(const InitializationSettings(android: android));
    final somwar = task == somwarTask;
    await notifications.show(
      somwar ? 108 : 109,
      somwar ? 'Somwar Darshan' : 'Festival Darshan',
      somwar
          ? "Today's Somwar Darshan is ready — tap to apply"
          : "Today's festival wallpaper is ready — tap to apply",
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sanctum_auto_wallpaper',
          'Somwar & Festival Darshan',
        ),
      ),
    );
    return true;
  });
}

class AutoWallpaperService {
  AutoWallpaperService({
    FlutterLocalNotificationsPlugin? notifications,
    SharedPreferences? prefs,
    this.enablePlatform = true,
  })  : _notifications = notifications ?? FlutterLocalNotificationsPlugin(),
        _prefs = prefs;

  final FlutterLocalNotificationsPlugin _notifications;
  SharedPreferences? _prefs;
  final bool enablePlatform;

  bool somwarEnabled = false;
  bool festivalEnabled = false;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    somwarEnabled = _prefs!.getBool('auto_somwar') ?? false;
    festivalEnabled = _prefs!.getBool('auto_festival') ?? false;
    if (!enablePlatform) return;
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _notifications.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await Workmanager().initialize(autoWallpaperCallbackDispatcher);
      } catch (_) {}
    }
  }

  Future<void> setSomwar(bool enabled) async {
    somwarEnabled = enabled;
    await _prefs?.setBool('auto_somwar', enabled);
    if (enabled) await _requestPermission();
    await _sync();
  }

  Future<void> setFestival(bool enabled) async {
    festivalEnabled = enabled;
    await _prefs?.setBool('auto_festival', enabled);
    if (enabled) await _requestPermission();
    await _sync();
  }

  Future<void> _requestPermission() async {
    if (!enablePlatform) return;
    await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> _sync() async {
    if (!enablePlatform) return;
    await _notifications.cancel(108);
    await _notifications.cancel(109);
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await Workmanager().cancelByUniqueName(somwarTask);
        await Workmanager().cancelByUniqueName(festivalTask);
      } catch (_) {}
    }

    if (somwarEnabled) {
      if (!kIsWeb && Platform.isAndroid) {
        try {
          await Workmanager().registerPeriodicTask(
            somwarTask,
            somwarTask,
            frequency: const Duration(days: 1),
            initialDelay: _delayUntilNextMondayMorning(),
            constraints: Constraints(networkType: NetworkType.not_required),
          );
        } catch (_) {}
      }
      await _scheduleNotification(
        id: 108,
        when: _nextMondayMorning(),
        title: 'Somwar Darshan',
        body: "Today's Somwar Darshan is ready — tap to apply",
      );
    }

    if (festivalEnabled) {
      if (!kIsWeb && Platform.isAndroid) {
        try {
          await Workmanager().registerPeriodicTask(
            festivalTask,
            festivalTask,
            frequency: const Duration(days: 1),
          );
        } catch (_) {}
      }
      await _scheduleNotification(
        id: 109,
        when: DateTime.now().add(const Duration(hours: 12)),
        title: 'Festival Darshan',
        body: "Today's festival wallpaper is ready — tap to apply",
      );
    }
  }

  Duration _delayUntilNextMondayMorning() {
    return _nextMondayMorning().difference(DateTime.now());
  }

  DateTime _nextMondayMorning() {
    final now = DateTime.now();
    var days = (DateTime.monday - now.weekday) % 7;
    var next = DateTime(now.year, now.month, now.day, 6).add(Duration(days: days));
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 7));
    }
    return next;
  }

  Future<void> _scheduleNotification({
    required int id,
    required DateTime when,
    required String title,
    required String body,
  }) async {
    final scheduled = tz.TZDateTime.from(when, tz.local);
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sanctum_auto_wallpaper',
          'Somwar & Festival Darshan',
          channelDescription: 'Fallback reminders when auto-apply is restricted',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
