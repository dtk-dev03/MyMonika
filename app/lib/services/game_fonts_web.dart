// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import '../build_info.dart';
import '../theme.dart';

/// Browser preview: lookalike fonts in the testing build, no game fonts.
class GameFonts {
  static Future<void> init() async {
    MmFonts.title = kTesting ? 'MmTitle' : null;
    MmFonts.text = kTesting ? 'MmText' : null;
    MmFonts.hand = kTesting ? 'MmHand' : null;
  }

  static Future<bool> get haveGameFonts async => false;
  static Future<int> importFromPack(String zipPath) async => 0;
  static Future<int> importFontFiles(List<String> paths) async => 0;
  static Future<void> reset() => init();
}
