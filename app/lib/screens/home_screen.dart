// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../conversation.dart';
import '../l10n/app_localizations.dart';
import '../lines.dart';
import '../theme.dart';
import '../widgets/room_scene.dart';
import '../widgets/textbox.dart';
import 'about_screen.dart';
import 'credits_screen.dart';
import 'history_screen.dart';
import 'outfits_screen.dart';
import 'settings_screen.dart';

/// Monika's room fills the whole screen. Her textbox floats on top at the
/// bottom while she talks, with a small menu row inside, like DDLC.
/// When she's done, the box slides away and three small buttons stay.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.lines,
    required this.firstStart,
  });

  final AppState state;
  final Lines lines;
  final bool firstStart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final Conversation _talk = Conversation(widget.state, widget.lines);
  final _taps = <DateTime>[];
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _talk.addListener(_changed);
    _talk.greet(firstStart: widget.firstStart);
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _changed());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _talk.removeListener(_changed);
    _talk.dispose();
    _clock?.cancel();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      final away =
          DateTime.now().difference(widget.state.lastOpen ?? DateTime(2000));
      // Greet again only after a real break, not after a quick glance.
      if (away.inMinutes >= 30) _talk.greet(firstStart: false);
      _talk.settingsChanged();
    } else if (s == AppLifecycleState.paused) {
      _talk.pause();
      widget.state.markOpened();
    }
  }

  void _tapped(String situation) {
    _talk.buzz();
    final now = DateTime.now();
    _taps
      ..add(now)
      ..removeWhere((t) => now.difference(t) > const Duration(seconds: 3));
    if (_taps.length >= 6) {
      _taps.clear();
      _talk.sayFrom('too_many_taps');
    } else {
      _talk.sayFrom(situation);
    }
  }

  Future<void> _open(Widget page) async {
    _talk.buzz();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    _talk.settingsChanged();
    _changed();
  }

  void _extras() {
    final t = AppLocalizations.of(context);
    final p = MmPalette.of(context);
    _talk.buzz();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.background,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Wrap(children: [
          if (Lines.isMonikaBirthday())
            ListTile(
              leading: Icon(Icons.cake_outlined, color: p.accent),
              title: Text(t.happyBirthdayMonika),
              onTap: () {
                Navigator.pop(ctx);
                _talk.sayFrom('monika_birthday_button');
              },
            ),
          ListTile(
            leading: Icon(Icons.history, color: p.accent),
            title: Text(t.history),
            onTap: () {
              Navigator.pop(ctx);
              _open(HistoryScreen(state: widget.state));
            },
          ),
          ListTile(
            leading: Icon(Icons.favorite_border, color: p.accent),
            title: Text(t.credits),
            onTap: () {
              Navigator.pop(ctx);
              _open(const CreditsScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.info_outline, color: p.accent),
            title: Text(t.about),
            onTap: () {
              Navigator.pop(ctx);
              _open(AboutScreen(state: widget.state));
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = widget.state;
    final p = MmPalette.of(context);
    final now = TimeOfDay.now().format(context);

    Widget menuLink(String label, VoidCallback onTap) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            child: Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.dialogueOutline.withValues(alpha: 0.85))),
          ),
        );

    final menu = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        menuLink(t.talk, _talk.talk),
        menuLink(t.outfits, () => _open(OutfitsScreen(state: s))),
        menuLink(t.history, () => _open(HistoryScreen(state: s))),
        menuLink(t.extras, _extras),
      ],
    );

    Widget pill({required Widget child, VoidCallback? onTap, String? label}) =>
        Semantics(
          button: onTap != null,
          label: label,
          child: Material(
            color: p.panel,
            shape:
                StadiumBorder(side: BorderSide(color: p.boxBorder, width: 2)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                child: child,
              ),
            ),
          ),
        );

    Widget label(String text) => Text(text,
        style: TextStyle(
            color: p.accent, fontWeight: FontWeight.w800, fontSize: 15));

    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        RoomScene(
          sky: s.currentSky,
          distance: s.distance,
          placeholderText: t.monikaPlaceholder,
          onHeadTap: () => _tapped('headpat'),
          onBodyTap: () => _tapped('cheek_poke'),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(children: [
              Row(children: [
                pill(
                  child: Text(now,
                      style: TextStyle(
                          color: p.text, fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                pill(
                  label: t.settings,
                  onTap: () => _open(SettingsScreen(
                      state: s,
                      lines: widget.lines,
                      onEasterEgg: () => _talk.sayFrom('easter_egg'))),
                  child: Icon(Icons.settings, color: p.accent, size: 20),
                ),
              ]),
              const Spacer(),
              AnimatedSwitcher(
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position:
                        Tween(begin: const Offset(0, 0.15), end: Offset.zero)
                            .animate(a),
                    child: child,
                  ),
                ),
                child: _talk.talking
                    ? MonikaTextbox(
                        key: const ValueKey('box'),
                        text: _talk.current!,
                        msPerLetter: s.msPerLetter,
                        menu: menu,
                        onNext: () {
                          _talk.buzz();
                          _talk.next();
                        },
                      )
                    : Row(
                        key: const ValueKey('buttons'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          pill(onTap: _talk.talk, child: label(t.talk)),
                          const SizedBox(width: 10),
                          pill(
                              onTap: () => _open(OutfitsScreen(state: s)),
                              child: label(t.outfits)),
                          const SizedBox(width: 10),
                          pill(onTap: _extras, child: label(t.extras)),
                        ],
                      ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
