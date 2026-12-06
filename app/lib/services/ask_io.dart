// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:io' show Platform;

import 'package:android_intent_plus/android_intent.dart';

/// Ask Monika: opens the phone's own Clock or Calendar app with everything
/// already filled in, so it lands in the user's normal apps.
class Ask {
  static bool get available => Platform.isAndroid;

  static Future<bool> setAlarm(int hour, int minute, String label) async {
    if (!available) return false;
    try {
      await AndroidIntent(
        action: 'android.intent.action.SET_ALARM',
        arguments: <String, dynamic>{
          'android.intent.extra.alarm.HOUR': hour,
          'android.intent.extra.alarm.MINUTES': minute,
          if (label.isNotEmpty) 'android.intent.extra.alarm.MESSAGE': label,
        },
      ).launch();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> addEvent(String title, DateTime start) async {
    if (!available) return false;
    try {
      await AndroidIntent(
        action: 'android.intent.action.INSERT',
        data: 'content://com.android.calendar/events',
        arguments: <String, dynamic>{
          'title': title,
          'beginTime': start.millisecondsSinceEpoch,
          'endTime': start.add(const Duration(hours: 1)).millisecondsSinceEpoch,
        },
      ).launch();
      return true;
    } catch (_) {
      return false;
    }
  }
}
