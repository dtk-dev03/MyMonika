// MyMonika - I'm going to take you somewhere
// Copyright (C) 2026 Timo Deckler (dtk-dev03)
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version. See LICENSE in the project root.

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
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
  final lines = await Lines.load(state);
  try {
    await Notifications.init();
    await Notifications.reschedule(state, lines);
  } catch (_) {
    // Notifications are optional; the app works without them.
  }
  runApp(MyMonikaApp(state: state, lines: lines));
}

class MyMonikaApp extends StatefulWidget {
  const MyMonikaApp({super.key, required this.state, required this.lines});
  final AppState state;
  final Lines lines;

  @override
  State<MyMonikaApp> createState() => _MyMonikaAppState();
}

class _MyMonikaAppState extends State<MyMonikaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Re-check day or night when the app comes back to the front.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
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
                      state: s, lines: widget.lines, firstStart: _justAccepted),
        );
      },
    );
  }
}
