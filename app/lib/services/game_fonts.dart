// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0
// Phones use the real file-based version; the browser preview uses a
// small stand-in, because browsers have no app files.
export 'game_fonts_web.dart' if (dart.library.io) 'game_fonts_io.dart';
