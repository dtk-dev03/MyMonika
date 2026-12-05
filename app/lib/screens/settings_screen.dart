// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../lines.dart';
import '../services/notifications.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.state,
    required this.lines,
    required this.onEasterEgg,
  });

  final AppState state;
  final Lines lines;
  final VoidCallback onEasterEgg;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _name = TextEditingController(text: widget.state.playerName);

  static const _languageNames = {
    'en': 'English',
    'de': 'Deutsch',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'es': 'Español',
    'fr': 'Français',
  };

  AppState get s => widget.state;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final old = s.playerName;
    await s.setPlayerName(_name.text);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    final isTimo = _name.text.trim().toLowerCase() == 'timo';
    if (isTimo && old.toLowerCase() != 'timo') {
      widget.onEasterEgg();
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final current = s.playerBirthday;
    final picked = await showDatePicker(
      context: context,
      initialDate: current == null
          ? DateTime(now.year - 18, now.month, now.day)
          : DateTime(now.year - 18, current.month, current.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) await s.setPlayerBirthday(picked);
    setState(() {});
  }

  Future<void> _pickTime(bool morning) async {
    final picked = await showTimePicker(
        context: context, initialTime: morning ? s.morningTime : s.bedtime);
    if (picked == null) return;
    await s.setNotif(
        morningAt: morning ? picked : null, bedAt: morning ? null : picked);
    await _apply();
  }

  Future<void> _toggle(bool morning, bool on) async {
    if (on) await Notifications.requestPermission();
    await s.setNotif(morning: morning ? on : null, night: morning ? null : on);
    await _apply();
  }

  Future<void> _apply() async {
    await Notifications.reschedule(s, widget.lines);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).toString();
    final bday = s.playerBirthday;
    final timeNames = {
      TimeMode.auto: t.timeAuto,
      TimeMode.sunrise: t.timeSunrise,
      TimeMode.day: t.timeDay,
      TimeMode.sunset: t.timeSunset,
      TimeMode.night: t.timeNight,
    };
    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      extendBodyBehindAppBar: true,
      body: PolkaDotBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MmCard(
                title: t.settingsYou,
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextField(
                      controller: _name,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _saveName(),
                      decoration: InputDecoration(
                        labelText: t.settingsPlayer,
                        suffixIcon: IconButton(
                          tooltip: t.save,
                          icon: const Icon(Icons.check, color: MmColors.pink),
                          onPressed: _saveName,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text(t.settingsBirthday),
                    subtitle: Text(bday == null
                        ? t.notSet
                        : DateFormat.MMMMd(lang).format(bday)),
                    trailing: const Icon(Icons.cake, color: MmColors.pink),
                    onTap: _pickBirthday,
                  ),
                ]),
              ),
              MmCard(
                title: t.settingsLanguage,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButton<String?>(
                        isExpanded: true,
                        value: s.locale?.languageCode,
                        items: [
                          DropdownMenuItem(value: null, child: Text(t.languagePhone)),
                          for (final c in AppState.languages)
                            DropdownMenuItem(value: c, child: Text(_languageNames[c]!)),
                        ],
                        onChanged: (v) => s.setLocale(v),
                      ),
                      Text(t.linesEnglishOnly,
                          style: const TextStyle(fontSize: 13, color: Colors.black54)),
                    ],
                  ),
                ),
              ),
              MmCard(
                title: t.settingsTimeOfDay,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in TimeMode.values)
                        ChoiceChip(
                          label: Text(timeNames[m]!),
                          selected: s.timeMode == m,
                          selectedColor: MmColors.pinkLight,
                          onSelected: (_) async {
                            await s.setTimeMode(m);
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                ),
              ),
              MmCard(
                title: t.settingsNotifications,
                child: Column(children: [
                  SwitchListTile(
                    title: Text(t.goodMorningMessage),
                    subtitle: Text(s.morningTime.format(context)),
                    value: s.morningOn,
                    onChanged: (v) => _toggle(true, v),
                  ),
                  if (s.morningOn)
                    TextButton(
                        onPressed: () => _pickTime(true),
                        child: Text(s.morningTime.format(context))),
                  SwitchListTile(
                    title: Text(t.goodNightMessage),
                    subtitle: Text(s.bedtime.format(context)),
                    value: s.nightOn,
                    onChanged: (v) => _toggle(false, v),
                  ),
                  if (s.nightOn)
                    TextButton(
                        onPressed: () => _pickTime(false),
                        child: Text(s.bedtime.format(context))),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: MmButton(
                      label: t.testNotification,
                      icon: Icons.notifications_active_outlined,
                      onPressed: () async {
                        await Notifications.requestPermission();
                        await Notifications.test(widget.lines);
                      },
                    ),
                  ),
                ]),
              ),
              MmCard(
                title: t.settingsSpritePack,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(t.spritePackLater),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
