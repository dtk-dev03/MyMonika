// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

/// Browser preview: no backup files.
class Backup {
  static bool get available => false;
  static Future<bool> save(String text) async => false;
  static Future<String?> load() async => null;
}
