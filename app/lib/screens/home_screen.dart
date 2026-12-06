// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quick_actions/quick_actions.dart';

import '../app_state.dart';
import '../conversation.dart';
import '../l10n/app_localizations.dart';
import '../lines.dart';
import '../services/ask.dart';
import '../services/notifications.dart';
import '../services/widget_bridge.dart';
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
    WidgetBridge.sync(widget.state, widget.lines);
    WidgetsBinding.instance.addPostFrameCallback((_) => _setUpShortcuts());
  }

  @override
  void didUpdateWidget(HomeScreen old) {
    super.didUpdateWidget(old);
    if (old.lines != widget.lines) {
      _talk.lines = widget.lines; // language changed
      WidgetBridge.sync(widget.state, widget.lines);
    }
  }

  /// Long-press the app icon: Talk, Outfits, History.
  void _setUpShortcuts() {
    if (!mounted) return;
    final t = AppLocalizations.of(context);
    try {
      const QuickActions()
        ..initialize((type) {
          if (!mounted) return;
          switch (type) {
            case 'talk':
              _talk.talk();
            case 'outfits':
              _open(OutfitsScreen(state: widget.state));
            case 'history':
              _open(HistoryScreen(state: widget.state));
          }
        })
        ..setShortcutItems([
          ShortcutItem(type: 'talk', localizedTitle: t.talk),
          ShortcutItem(type: 'outfits', localizedTitle: t.outfits),
          ShortcutItem(type: 'history', localizedTitle: t.history),
        ]);
    } catch (_) {
      // Not available here (e.g. the browser preview).
    }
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
    WidgetBridge.sync(widget.state, widget.lines);
    if (!widget.state.tourDone) _talk.startTour(); // "Show the tour again"
    _changed();
  }

  /// Talk menu: chat, a kiss (when romantic lines are on), Ask Monika.
  void _talkMenu() {
    final t = AppLocalizations.of(context);
    final p = MmPalette.of(context);
    _talk.buzz();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.background,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: Icon(Icons.chat_bubble_outline, color: p.accent),
            title: Text(t.talkChat),
            onTap: () {
              Navigator.pop(ctx);
              _talk.talk();
            },
          ),
          if (widget.state.romanticLines)
            ListTile(
              leading: Icon(Icons.favorite, color: p.accent),
              title: Text(t.kiss),
              onTap: () {
                Navigator.pop(ctx);
                _talk.kiss();
              },
            ),
          ListTile(
            leading: Icon(Icons.alarm, color: p.accent),
            title: Text(t.askAlarm),
            onTap: () {
              Navigator.pop(ctx);
              _askAlarm();
            },
          ),
          ListTile(
            leading: Icon(Icons.event, color: p.accent),
            title: Text(t.askEvent),
            onTap: () {
              Navigator.pop(ctx);
              _askEvent(reminder: false);
            },
          ),
          ListTile(
            leading: Icon(Icons.notifications_active_outlined, color: p.accent),
            title: Text(t.askReminder),
            onTap: () {
              Navigator.pop(ctx);
              _askEvent(reminder: true);
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _askAlarm() async {
    final at = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (at == null || !mounted) return;
    final ok = await Ask.setAlarm(at.hour, at.minute, '');
    if (!mounted) return;
    if (ok) {
      _talk.sayFrom('ask_alarm_set', extra: {'time': at.format(context)});
    } else {
      _notAvailable();
    }
  }

  /// Calendar event or reminder: ask what and when, then do it.
  Future<void> _askEvent({required bool reminder}) async {
    final t = AppLocalizations.of(context);
    final c = TextEditingController();
    final what = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(reminder ? t.askReminder : t.askEvent),
        content: TextField(
            controller: c,
            autofocus: true,
            decoration: InputDecoration(labelText: t.askWhat)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: Text(t.save)),
        ],
      ),
    );
    c.dispose();
    if (what == null || what.isEmpty || !mounted) return;
    final now = DateTime.now();
    final day = await showDatePicker(
        context: context,
        initialDate: now,
        firstDate: now,
        lastDate: now.add(const Duration(days: 730)));
    if (day == null || !mounted) return;
    final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))));
    if (time == null || !mounted) return;
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (reminder) {
      await Notifications.requestPermission();
      await Notifications.remindAt(
          at, widget.lines.pick('ask_reminder', extra: {'event': what}));
      _talk.sayFrom('ask_reminder_set', extra: {'event': what});
    } else if (await Ask.addEvent(what, at)) {
      _talk.sayFrom('ask_event_added', extra: {'event': what});
    } else {
      _notAvailable();
    }
  }

  void _notAvailable() {
    final t = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.askNotAvailable)));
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
        menuLink(t.talk, _talkMenu),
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
                      onEasterEgg: () => _talk.sayFrom('easter_egg_timo'))),
                  child: Icon(Icons.settings, color: p.accent, size: 20),
                ),
              ]),
              const Spacer(),
              if (_talk.inTour)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: pill(
                      onTap: _talk.skipTour,
                      child: label(t.skipTour),
                    ),
                  ),
                ),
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
                        text: _talk.current!.text,
                        msPerLetter: s.msPerLetter,
                        menu: _talk.current!.isQuestion ? null : menu,
                        choices: [
                          for (final c in _talk.current!.choices) c.label
                        ],
                        onChoice: (i) {
                          _talk.buzz();
                          _talk.answer(_talk.current!.choices[i]);
                        },
                        onNext: () {
                          _talk.buzz();
                          _talk.next();
                        },
                      )
                    : Row(
                        key: const ValueKey('buttons'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          pill(onTap: _talkMenu, child: label(t.talk)),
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
