// MyMonika - I'm going to take you somewhere
// Copyright (C) 2026 Timo Deckler (dtk-dev03)
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version. See LICENSE in the project root.

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'dart:async';

import 'package:flutter/foundation.dart' show LicenseRegistry, LicenseEntryWithLineBreaks;
import 'package:flutter/services.dart'
    show rootBundle, SystemChrome, DeviceOrientation;
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'build_info.dart';
import 'l10n/app_localizations.dart';
import 'lines.dart';
import 'screens/home_screen.dart';
import 'screens/notice_screen.dart';
import 'screens/pack_needed_screen.dart';
import 'services/game_fonts.dart';
import 'services/notifications.dart';
import 'theme.dart';
import 'widgets/polka_dots.dart';
import 'package:battery_plus/battery_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  for (final f in ['Fredoka', 'Nunito', 'Gaegu']) {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(
          ['$f font'], await rootBundle.loadString('assets/fonts/OFL-$f.txt'));
    });
  }
  await GameFonts.init();
  final state = await AppState.load();
  final lines = await Lines.load(state, lang: linesLanguage(state));
  try {
    await Notifications.init();
    await Notifications.reschedule(state, lines);
  } catch (_) {
    // Notifications are optional; the app works without them.
  }
  runApp(MyMonikaApp(state: state, lines: lines));
}

/// The language for Monika's lines: the chosen one, else the phone's,
/// else English.
String linesLanguage(AppState s) {
  final code = s.locale?.languageCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return AppState.languages.contains(code) ? code : 'en';
}

class MyMonikaApp extends StatefulWidget {
  const MyMonikaApp({
    super.key,
    required this.state,
    required this.lines,
    this.watchBattery = true,
  });
  final AppState state;
  final Lines lines;

  /// Off in tests, where there is no battery to ask.
  final bool watchBattery;

  @override
  State<MyMonikaApp> createState() => _MyMonikaAppState();
}

class _MyMonikaAppState extends State<MyMonikaApp> with WidgetsBindingObserver {
  late Lines _lines = widget.lines;
  late String _linesLang = linesLanguage(widget.state);
  Timer? _batteryTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.state.addListener(_maybeReloadLines);
    if (widget.watchBattery) {
      _checkBattery();
      _batteryTimer =
          Timer.periodic(const Duration(minutes: 5), (_) => _checkBattery());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.state.removeListener(_maybeReloadLines);
    _batteryTimer?.cancel();
    super.dispose();
  }

  /// The user picked another language: load Monika's lines in it.
  Future<void> _maybeReloadLines() async {
    final lang = linesLanguage(widget.state);
    if (lang == _linesLang) return;
    _linesLang = lang;
    final l = await Lines.load(widget.state, lang: lang);
    if (mounted) setState(() => _lines = l);
  }

  /// Battery saver: calmer animations while the battery is low.
  Future<void> _checkBattery() async {
    try {
      final b = Battery();
      final low = await b.batteryLevel < 20 || await b.isInBatterySaveMode;
      widget.state.lowBattery = low;
      PolkaDotBackground.calm = widget.state.calmAnimations;
    } catch (_) {
      // Battery info not available (e.g. some browsers).
    }
  }

  // Re-check day or night when the app comes back to the front.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (widget.watchBattery) _checkBattery();
      setState(() {});
    }
  }

  /// True only right after the notice was accepted for the first time.
  bool _justAccepted = false;

  void _applyOrientation() {
    SystemChrome.setPreferredOrientations(widget.state.allowSideways
        ? const []
        : const [DeviceOrientation.portraitUp]);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        _applyOrientation();
        final s = widget.state;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: s.themeMode,
          locale: s.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          title: kTesting ? 'MyMonika Testing' : 'MyMonika',
          builder: (context, child) => kTesting
              ? Banner(
                  message: 'TESTING',
                  location: BannerLocation.topEnd,
                  color: const Color(0xFFBB5599),
                  child: child!,
                )
              : child!,
          home: !s.noticeAccepted
              ? NoticeScreen(
                  onLanguage: s.chooseLanguage,
                  onAccept: () {
                    _justAccepted = true;
                    s.acceptNotice();
                  })
              : (!kTesting && !s.hasPack)
                  ? const PackNeededScreen()
                  : HomeScreen(
                      state: s, lines: _lines, firstStart: _justAccepted),
        );
      },
    );
  }
}
