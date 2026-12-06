// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

/// Browser preview: no Clock or Calendar app to open.
class Ask {
  static bool get available => false;
  static Future<bool> setAlarm(int hour, int minute, String label) async => false;
  static Future<bool> addEvent(String title, DateTime start) async => false;
}
