// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../lines.dart';
import '../build_info.dart';
import '../services/game_fonts.dart';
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

  Future<void> _importFonts() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Accept the pack .zip, or the font files from an unzipped pack.
    // FileType.any, because some phones hide .ttf/.zip with a filter.
    final picked = await FilePicker.pickFiles(
      type: FileType.any,
      allowMultiple: true,
    );
    final paths = [
      for (final f in picked)
        if (f.path != null) f.path!,
    ];
    if (paths.isEmpty) return;
    var found = 0;
    try {
      final zips = paths.where((p) => p.toLowerCase().endsWith('.zip'));
      if (zips.isNotEmpty) {
        found = await GameFonts.importFromPack(zips.first);
      } else {
        found = await GameFonts.importFontFiles(paths);
      }
    } catch (_) {
      found = 0;
    }
    messenger.showSnackBar(
        SnackBar(content: Text(found > 0 ? t.fontsLoaded : t.fontsNotFound)));
    if (found > 0) s.refresh();
  }

  Widget _notifRow(String label, bool on, TimeOfDay at, VoidCallback toggle,
      VoidCallback pickTime) {
    return Row(children: [
      Expanded(child: MmCheck(label: label, selected: on, onTap: toggle)),
      if (on)
        TextButton(
          onPressed: pickTime,
          child: Text(at.format(context),
              style: TextStyle(
                  fontFamily: MmFonts.hand,
                  fontSize: 22,
                  color: MmPalette.of(context).accent)),
        ),
      const SizedBox(width: 8),
    ]);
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
    final uiNames = {
      UiMode.phone: t.uiPhone,
      UiMode.light: t.uiLight,
      UiMode.dark: t.uiDark,
      UiMode.dayNight: t.uiDayNight,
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
                          icon: Icon(Icons.check, color: MmPalette.of(context).accent),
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
                    trailing: Icon(Icons.cake, color: MmPalette.of(context).accent),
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
                          style: TextStyle(fontSize: 13, color: MmPalette.of(context).muted)),
                    ],
                  ),
                ),
              ),
              MmCard(
                title: t.settingsAppearance,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Wrap(children: [
                    for (final m in UiMode.values)
                      MmCheck(
                        label: uiNames[m]!,
                        selected: s.uiMode == m,
                        onTap: () => s.setUiMode(m),
                      ),
                  ]),
                ),
              ),
              MmCard(
                title: t.settingsTimeOfDay,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Wrap(children: [
                    for (final m in TimeMode.values)
                      MmCheck(
                        label: timeNames[m]!,
                        selected: s.timeMode == m,
                        onTap: () async {
                          await s.setTimeMode(m);
                          setState(() {});
                        },
                      ),
                  ]),
                ),
              ),
              MmCard(
                title: t.settingsNotifications,
                child: Column(children: [
                  _notifRow(t.goodMorningMessage, s.morningOn, s.morningTime,
                      () => _toggle(true, !s.morningOn), () => _pickTime(true)),
                  _notifRow(t.goodNightMessage, s.nightOn, s.bedtime,
                      () => _toggle(false, !s.nightOn), () => _pickTime(false)),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.spritePackLater),
                      if (kTesting) ...[
                        const SizedBox(height: 12),
                        Text(t.fontsHowTo,
                            style: TextStyle(
                                fontSize: 13,
                                color: MmPalette.of(context).muted)),
                        const SizedBox(height: 6),
                        MmButton(
                          label: t.testingFonts,
                          icon: Icons.font_download_outlined,
                          size: 18,
                          onPressed: _importFonts,
                        ),
                        MmButton(
                          label: t.testingFontsReset,
                          icon: Icons.restart_alt,
                          size: 18,
                          onPressed: () async {
                            await GameFonts.reset();
                            s.refresh();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
