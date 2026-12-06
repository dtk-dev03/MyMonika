// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../app_state.dart';
import '../lines.dart';

/// Good-morning and good-night messages from Monika.
class Notifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _morningId = 1, _nightId = 2, _testId = 99;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'monika',
      'Monika',
      channelDescription: "Monika's messages",
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(_guessLocation());
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  /// Picks a time zone that matches the phone's current offset and name.
  static tz.Location _guessLocation() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    tz.Location? sameOffset;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      final zone = loc.currentTimeZone;
      if (zone.offset != offset) continue;
      if (zone.abbreviation == now.timeZoneName) return loc;
      sameOffset ??= loc;
    }
    return sameOffset ?? tz.UTC;
  }

  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final a = await android?.requestNotificationsPermission();
    final i = await ios?.requestPermissions(alert: true, sound: true);
    return (a ?? i) ?? false;
  }

  static Future<void> test(Lines lines) => _plugin.show(
        id: _testId,
        title: 'Monika',
        body: lines.pick('good_morning'),
        notificationDetails: _details,
      );

  /// Re-plans both daily messages from the current settings.
  static Future<void> reschedule(AppState s, Lines lines) async {
    await _plugin.cancel(id: _morningId);
    await _plugin.cancel(id: _nightId);
    if (s.morningOn) {
      await _daily(_morningId, s.morningTime.hour, s.morningTime.minute,
          lines.pick('good_morning'));
    }
    if (s.nightOn) {
      await _daily(
          _nightId, s.bedtime.hour, s.bedtime.minute, lines.pick('good_night'));
    }
  }

  /// A one-time reminder from "Ask Monika".
  static Future<void> remindAt(DateTime at, String body) async {
    final when = tz.TZDateTime.from(at, tz.local);
    await _plugin.zonedSchedule(
      id: 1000 + (at.millisecondsSinceEpoch ~/ 60000) % 100000,
      title: 'Monika',
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> _daily(int id, int hour, int minute, String body) async {
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: id,
      title: 'Monika',
      body: body,
      scheduledDate: at,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
