// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../lines.dart';
import '../build_info.dart';
import '../services/backup.dart';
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
  void initState() {
    super.initState();
    s.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    s.removeListener(_rebuild);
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

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _confirmDeleteAll() async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.deleteAll),
        content: Text(t.deleteAllWarning),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC0392B)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await GameFonts.reset();
    await s.deleteAll();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Widget _sub(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Text(text,
            style: TextStyle(
                fontWeight: FontWeight.w800,
                color: MmPalette.of(context).text)),
      );

  Widget _timeButton(TimeOfDay at, Future<void> Function(TimeOfDay) set) =>
      TextButton(
        onPressed: () async {
          final v = await showTimePicker(context: context, initialTime: at);
          if (v != null) await set(v);
        },
        child: Text(at.format(context),
            style: TextStyle(
                fontFamily: MmFonts.hand,
                fontSize: 20,
                color: MmPalette.of(context).accent)),
      );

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
    final distNames = {
      Distance.close: t.distanceClose,
      Distance.normal: t.distanceNormal,
      Distance.far: t.distanceFar,
    };
    final chatterNames = {
      Chatter.never: t.chatterNever,
      Chatter.rarely: t.chatterRarely,
      Chatter.sometimes: t.chatterSometimes,
      Chatter.often: t.chatterOften,
    };
    final speedNames = {
      TextSpeed.slow: t.speedSlow,
      TextSpeed.normal: t.speedNormal,
      TextSpeed.fast: t.speedFast,
      TextSpeed.instant: t.speedInstant,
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
                title: t.settingsMonika,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sub(t.distance),
                      Wrap(children: [
                        for (final d in Distance.values)
                          MmCheck(
                            label: distNames[d]!,
                            selected: s.distance == d,
                            onTap: () => s.setDistance(d),
                          ),
                      ]),
                      _sub(t.randomChatter),
                      Wrap(children: [
                        for (final c in Chatter.values)
                          MmCheck(
                            label: chatterNames[c]!,
                            selected: s.chatter == c,
                            onTap: () => s.setChatter(c),
                          ),
                      ]),
                      _sub(t.whatSheTalksAbout),
                      MmCheck(
                        label: t.romanticLines,
                        selected: s.romanticLines,
                        onTap: () => s.setRomanticLines(!s.romanticLines),
                      ),
                      MmCheck(
                        label: t.sensitiveMode,
                        selected: s.sensitiveMode,
                        onTap: () => s.setSensitiveMode(!s.sensitiveMode),
                      ),
                      _sub(t.textSpeed),
                      Wrap(children: [
                        for (final x in TextSpeed.values)
                          MmCheck(
                            label: speedNames[x]!,
                            selected: s.textSpeed == x,
                            onTap: () => s.setTextSpeed(x),
                          ),
                      ]),
                    ],
                  ),
                ),
              ),
              MmCard(
                title: t.widgetTitle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(children: [
                        MmCheck(
                          label: t.widgetRoom,
                          selected: s.widgetStyle == WidgetStyle.room,
                          onTap: () => s.setWidgetStyle(WidgetStyle.room),
                        ),
                        MmCheck(
                          label: t.widgetJustMonika,
                          selected: s.widgetStyle == WidgetStyle.justMonika,
                          onTap: () => s.setWidgetStyle(WidgetStyle.justMonika),
                        ),
                      ]),
                      _sub(t.widgetTextTitle),
                      Wrap(children: [
                        MmCheck(
                          label: t.widgetTextOff,
                          selected: s.widgetText == WidgetText.off,
                          onTap: () => s.setWidgetText(WidgetText.off),
                        ),
                        MmCheck(
                          label: t.widgetTextWhile(s.widgetSeconds),
                          selected: s.widgetText == WidgetText.forAWhile,
                          onTap: () => s.setWidgetText(WidgetText.forAWhile),
                        ),
                        MmCheck(
                          label: t.widgetTextAlways,
                          selected: s.widgetText == WidgetText.always,
                          onTap: () => s.setWidgetText(WidgetText.always),
                        ),
                      ]),
                      if (s.widgetText == WidgetText.forAWhile)
                        Wrap(children: [
                          for (final sec in const [10, 30])
                            MmCheck(
                              label: t.seconds(sec),
                              selected: s.widgetSeconds == sec,
                              onTap: () => s.setWidgetSeconds(sec),
                            ),
                        ]),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Text(t.widgetHowTo,
                            style: TextStyle(
                                fontSize: 13,
                                color: MmPalette.of(context).muted)),
                      ),
                    ],
                  ),
                ),
              ),
              MmCard(
                title: t.settingsNotifications,
                child: Column(children: [
                  _notifRow(t.goodMorningMessage, s.morningOn, s.morningTime,
                      () => _toggle(true, !s.morningOn), () => _pickTime(true)),
                  _notifRow(t.goodNightMessage, s.nightOn, s.bedtime,
                      () => _toggle(false, !s.nightOn), () => _pickTime(false)),
                  Row(children: [
                    Expanded(
                      child: MmCheck(
                        label: t.quietHours,
                        selected: s.quietOn,
                        onTap: () => s.setQuiet(on: !s.quietOn),
                      ),
                    ),
                    if (s.quietOn) ...[
                      _timeButton(s.quietFrom, (v) => s.setQuiet(from: v)),
                      Text('–', style: TextStyle(color: MmPalette.of(context).muted)),
                      _timeButton(s.quietTo, (v) => s.setQuiet(to: v)),
                    ],
                    const SizedBox(width: 8),
                  ]),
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
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 6),
                  title: OutlinedLabel(t.moreOptions, size: 22, align: TextAlign.left),
                  children: [
                    MmCard(
                      child: Column(children: [
                        MmCheck(
                          label: t.vibrations,
                          selected: s.vibrations,
                          onTap: () => s.setVibrations(!s.vibrations),
                        ),
                        MmCheck(
                          label: t.allowSideways,
                          selected: s.allowSideways,
                          onTap: () => s.setAllowSideways(!s.allowSideways),
                        ),
                        MmCheck(
                          label: t.batterySaver,
                          selected: s.batterySaver,
                          onTap: () => s.setBatterySaver(!s.batterySaver),
                        ),
                      ]),
                    ),
                    MmCard(
                      child: Column(children: [
                        ListTile(
                          leading: Icon(Icons.replay,
                              color: MmPalette.of(context).accent),
                          title: Text(t.showTourAgain),
                          onTap: () async {
                            await s.resetTour();
                            if (context.mounted) Navigator.of(context).pop();
                          },
                        ),
                        if (Backup.available) ...[
                          ListTile(
                            leading: Icon(Icons.save_alt,
                                color: MmPalette.of(context).accent),
                            title: Text(t.backupSave),
                            onTap: () async {
                              final ok = await Backup.save(s.exportBackup());
                              _toast(ok ? t.backupSaved : t.somethingWrong);
                            },
                          ),
                          ListTile(
                            leading: Icon(Icons.restore,
                                color: MmPalette.of(context).accent),
                            title: Text(t.backupRestore),
                            onTap: () async {
                              final text = await Backup.load();
                              if (text == null) return;
                              final ok = await s.importBackup(text);
                              _toast(ok ? t.backupRestored : t.backupWrongFile);
                            },
                          ),
                        ],
                        ListTile(
                          leading: const Icon(Icons.delete_forever,
                              color: Color(0xFFC0392B)),
                          title: Text(t.deleteAll),
                          onTap: _confirmDeleteAll,
                        ),
                      ]),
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
            ],
          ),
        ),
      ),
    );
  }
}
