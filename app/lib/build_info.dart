// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

/// True in the "MyMonika Testing" build (built with
/// --dart-define=MM_TESTING=true). Everything is unlocked there, so the
/// app can be tried without a Monika pack.
const bool kTesting = bool.fromEnvironment('MM_TESTING');
