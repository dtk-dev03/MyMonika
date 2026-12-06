// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0
// Phones get real notifications; the browser preview gets a stand-in.
export 'notifications_web.dart' if (dart.library.io) 'notifications_io.dart';
