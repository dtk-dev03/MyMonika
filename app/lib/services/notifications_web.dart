// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import '../app_state.dart';
import '../lines.dart';

/// Browser preview: notifications do nothing.
class Notifications {
  static Future<void> init() async {}
  static Future<bool> requestPermission() async => false;
  static Future<void> test(Lines lines) async {}
  static Future<void> reschedule(AppState s, Lines lines) async {}
  static Future<void> remindAt(DateTime at, String body) async {}
}
