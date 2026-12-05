// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../lines.dart';
import '../services/widget_bridge.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/monika_stage.dart';
import '../widgets/polka_dots.dart';
import '../widgets/textbox.dart';
import 'credits_screen.dart';
import 'outfits_screen.dart';
import 'settings_screen.dart';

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
  late String _line;
  final _taps = <DateTime>[];
  bool _birthdayThanked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _line = widget.lines.pick(
        widget.lines.openingSituation(firstStart: widget.firstStart));
    widget.state.markOpened();
    _pushToWidget();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      setState(() {
        _line = widget.lines
            .pick(widget.lines.openingSituation(firstStart: false));
      });
      widget.state.markOpened();
      _pushToWidget();
    }
  }

  void _say(String situation) {
    setState(() => _line = widget.lines.pick(situation));
    _pushToWidget();
  }

  void _pushToWidget() =>
      WidgetBridge.update(line: _line, sky: widget.state.currentSky);

  void _tapped(String situation) {
    final now = DateTime.now();
    _taps
      ..add(now)
      ..removeWhere((t) => now.difference(t) > const Duration(seconds: 3));
    if (_taps.length >= 6) {
      _taps.clear();
      _say('too_many_taps');
    } else {
      _say(situation);
    }
  }

  void _talk() {
    const chat = ['drink_water', 'study_break'];
    final h = DateTime.now().hour;
    final greeting = h < 12
        ? 'good_morning'
        : h < 18
            ? 'good_afternoon'
            : 'good_evening';
    final pool = [...chat, greeting];
    _say((pool..shuffle()).first);
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = widget.state;
    final bday = Lines.isMonikaBirthday();
    return Scaffold(
      body: PolkaDotBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('assets/logo.png', width: 40),
                  ),
                  const SizedBox(width: 10),
                  OutlinedLabel(t.appTitle, size: 26),
                  const Spacer(),
                  IconButton(
                    tooltip: t.settings,
                    icon: Icon(Icons.settings, color: MmPalette.of(context).accent),
                    onPressed: () => _open(SettingsScreen(
                        state: s,
                        lines: widget.lines,
                        onEasterEgg: () => _say('easter_egg'))),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              MonikaStage(
                sky: s.currentSky,
                placeholderText: t.monikaPlaceholder,
                onHeadTap: () => _tapped('headpat'),
                onCheekTap: () => _tapped('cheek_poke'),
              ),
              const SizedBox(height: 8),
              MonikaTextbox(text: _line, onNext: _talk),
              const SizedBox(height: 18),
              if (bday && !_birthdayThanked) ...[
                Center(
                  child: MmButton(
                    label: t.happyBirthdayMonika,
                    icon: Icons.cake,
                    filled: true,
                    onPressed: () {
                      _birthdayThanked = true;
                      _say('monika_birthday_button');
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  MmButton(
                      label: t.talk,
                      icon: Icons.chat_bubble_outline,
                      onPressed: _talk),
                  MmButton(
                      label: t.outfits,
                      icon: Icons.checkroom,
                      onPressed: () => _open(OutfitsScreen(state: s))),
                  MmButton(
                      label: t.credits,
                      icon: Icons.favorite_border,
                      onPressed: () => _open(const CreditsScreen())),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
