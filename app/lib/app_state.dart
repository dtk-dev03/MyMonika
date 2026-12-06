// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which sky to show behind Monika.
enum TimeMode { auto, sunrise, day, sunset, night }

/// Light or dark look. [dayNight] turns dark at night, like MAS's
/// day/night interface option.
enum UiMode { phone, light, dark, dayNight }

/// How close the view is to Monika.
enum Distance { close, normal, far }

/// How often Monika talks by herself while the app is open.
enum Chatter { never, rarely, sometimes, often }

/// How fast her text types out.
enum TextSpeed { slow, normal, fast, instant }

/// How the home-screen widget looks.
enum WidgetStyle { room, justMonika }

/// When the widget shows her latest line.
enum WidgetText { off, forAWhile, always }

/// One line Monika said, for the History page.
class SaidLine {
  SaidLine(this.text, this.at, {this.favourite = false});
  final String text;
  final DateTime at;
  bool favourite;

  Map<String, Object> toJson() =>
      {'t': text, 'a': at.toIso8601String(), 'f': favourite};
  static SaidLine fromJson(Map<String, dynamic> j) => SaidLine(
      j['t'] as String, DateTime.parse(j['a'] as String),
      favourite: j['f'] == true);
}

/// All settings the user can change, saved on the phone.
class AppState extends ChangeNotifier {
  AppState(this._p);
  final SharedPreferences _p;

  static Future<AppState> load() async =>
      AppState(await SharedPreferences.getInstance());

  // --- first run ---------------------------------------------------------
  bool get noticeAccepted => _p.getBool('noticeAccepted') ?? false;
  Future<void> acceptNotice() async {
    await _p.setBool('noticeAccepted', true);
    _p.getString('firstOpen') ??
        await _p.setString('firstOpen', DateTime.now().toIso8601String());
    notifyListeners();
  }

  DateTime get firstOpen =>
      DateTime.tryParse(_p.getString('firstOpen') ?? '') ?? DateTime.now();

  /// Days since the app was first opened (day 0 = first day).
  int get daysTogether {
    final a = DateUtils.dateOnly(firstOpen);
    final b = DateUtils.dateOnly(DateTime.now());
    return b.difference(a).inDays;
  }

  DateTime? get lastOpen => DateTime.tryParse(_p.getString('lastOpen') ?? '');
  Future<void> markOpened() =>
      _p.setString('lastOpen', DateTime.now().toIso8601String());

  // --- player ------------------------------------------------------------
  String get playerName => _p.getString('playerName') ?? '';
  Future<void> setPlayerName(String v) async {
    await _p.setString('playerName', v.trim());
    notifyListeners();
  }

  /// Birthday as month and day only (no year is stored).
  DateTime? get playerBirthday {
    final m = _p.getInt('bdayMonth'), d = _p.getInt('bdayDay');
    if (m == null || d == null) return null;
    return DateTime(2000, m, d);
  }

  Future<void> setPlayerBirthday(DateTime? v) async {
    if (v == null) {
      await _p.remove('bdayMonth');
      await _p.remove('bdayDay');
    } else {
      await _p.setInt('bdayMonth', v.month);
      await _p.setInt('bdayDay', v.day);
    }
    notifyListeners();
  }

  // --- language ----------------------------------------------------------
  static const languages = ['en', 'de', 'zh', 'ja', 'ko', 'es', 'fr'];

  /// null = follow the phone's language.
  Locale? get locale {
    final c = _p.getString('locale');
    return c == null ? null : Locale(c);
  }

  Future<void> setLocale(String? code) async {
    code == null ? await _p.remove('locale') : await _p.setString('locale', code);
    notifyListeners();
  }

  // --- time of day -------------------------------------------------------
  TimeMode get timeMode =>
      TimeMode.values[(_p.getInt('timeMode') ?? 0).clamp(0, 4)];
  Future<void> setTimeMode(TimeMode m) async {
    await _p.setInt('timeMode', m.index);
    notifyListeners();
  }

  /// The sky right now. Simple clock rules for now; real sunrise and
  /// sunset times for the user's location can come later.
  TimeMode get currentSky {
    if (timeMode != TimeMode.auto) return timeMode;
    final h = DateTime.now().hour;
    if (h >= 5 && h < 7) return TimeMode.sunrise;
    if (h >= 7 && h < 18) return TimeMode.day;
    if (h >= 18 && h < 20) return TimeMode.sunset;
    return TimeMode.night;
  }

  // --- light / dark look ---------------------------------------------------
  UiMode get uiMode => UiMode.values[(_p.getInt('uiMode') ?? 0).clamp(0, 3)];
  Future<void> setUiMode(UiMode m) async {
    await _p.setInt('uiMode', m.index);
    notifyListeners();
  }

  ThemeMode get themeMode {
    switch (uiMode) {
      case UiMode.light:
        return ThemeMode.light;
      case UiMode.dark:
        return ThemeMode.dark;
      case UiMode.dayNight:
        return currentSky == TimeMode.night ? ThemeMode.dark : ThemeMode.light;
      case UiMode.phone:
        return ThemeMode.system;
    }
  }

  // --- notifications -----------------------------------------------------
  bool get morningOn => _p.getBool('morningOn') ?? false;
  bool get nightOn => _p.getBool('nightOn') ?? false;
  TimeOfDay get morningTime => _time('morningTime', 7, 30);
  TimeOfDay get bedtime => _time('bedtime', 22, 30);

  TimeOfDay _time(String k, int h, int m) {
    final v = _p.getInt(k);
    return v == null ? TimeOfDay(hour: h, minute: m) : TimeOfDay(hour: v ~/ 60, minute: v % 60);
  }

  Future<void> setNotif({bool? morning, bool? night, TimeOfDay? morningAt, TimeOfDay? bedAt}) async {
    if (morning != null) await _p.setBool('morningOn', morning);
    if (night != null) await _p.setBool('nightOn', night);
    if (morningAt != null) await _p.setInt('morningTime', morningAt.hour * 60 + morningAt.minute);
    if (bedAt != null) await _p.setInt('bedtime', bedAt.hour * 60 + bedAt.minute);
    notifyListeners();
  }

  // --- outfits ------------------------------------------------------------
  /// Saved outfits by name. As many as the user likes.
  List<String> get outfits => _p.getStringList('outfits') ??
      (_p.getStringList('outfitSlots') ?? const [])
          .where((e) => e.isNotEmpty)
          .toList();

  Future<void> _setOutfits(List<String> l) async {
    await _p.setStringList('outfits', l);
    notifyListeners();
  }

  Future<void> addOutfit(String name) => _setOutfits([...outfits, name.trim()]);
  Future<void> renameOutfit(int i, String name) =>
      _setOutfits([...outfits]..[i] = name.trim());
  Future<void> deleteOutfit(int i) => _setOutfits([...outfits]..removeAt(i));

  /// Expression presets: name -> MAS expression code (e.g. "1eua").
  Map<String, String> get presets {
    final raw = _p.getString('presets');
    if (raw == null) return {};
    return Map<String, String>.from(jsonDecode(raw) as Map);
  }

  Future<void> savePreset(String name, String code) async {
    final m = presets..[name.trim()] = code.trim();
    await _p.setString('presets', jsonEncode(m));
    notifyListeners();
  }

  Future<void> deletePreset(String name) async {
    final m = presets..remove(name);
    await _p.setString('presets', jsonEncode(m));
    notifyListeners();
  }

  // --- Monika pack ---------------------------------------------------------
  /// True once the user's personal Monika pack has been imported.
  bool get hasPack => _p.getBool('packImported') ?? false;

  /// Rebuild the app, e.g. after new fonts were loaded.
  void refresh() => notifyListeners();

  // --- language chosen on first start ---------------------------------------
  bool get languageChosen => _p.getBool('languageChosen') ?? false;
  Future<void> chooseLanguage(String code) async {
    await _p.setString('locale', code);
    await _p.setBool('languageChosen', true);
    notifyListeners();
  }

  // --- Monika and talking ------------------------------------------------------
  Distance get distance => Distance.values[(_p.getInt('distance') ?? 1).clamp(0, 2)];
  Future<void> setDistance(Distance d) => _setInt('distance', d.index);

  Chatter get chatter => Chatter.values[(_p.getInt('chatter') ?? 2).clamp(0, 3)];
  Future<void> setChatter(Chatter c) => _setInt('chatter', c.index);

  TextSpeed get textSpeed =>
      TextSpeed.values[(_p.getInt('textSpeed') ?? 1).clamp(0, 3)];
  Future<void> setTextSpeed(TextSpeed t) => _setInt('textSpeed', t.index);

  /// Milliseconds per letter while typing.
  int get msPerLetter => const [45, 28, 12, 0][textSpeed.index];

  // --- quiet hours ---------------------------------------------------------------
  bool get quietOn => _p.getBool('quietOn') ?? false;
  TimeOfDay get quietFrom => _time('quietFrom', 22, 0);
  TimeOfDay get quietTo => _time('quietTo', 7, 0);
  Future<void> setQuiet({bool? on, TimeOfDay? from, TimeOfDay? to}) async {
    if (on != null) await _p.setBool('quietOn', on);
    if (from != null) await _p.setInt('quietFrom', from.hour * 60 + from.minute);
    if (to != null) await _p.setInt('quietTo', to.hour * 60 + to.minute);
    notifyListeners();
  }

  /// Is it quiet time right now? Works across midnight (e.g. 22:00-07:00).
  bool isQuietNow([DateTime? now]) {
    if (!quietOn) return false;
    final n = now ?? DateTime.now();
    final m = n.hour * 60 + n.minute;
    final f = quietFrom.hour * 60 + quietFrom.minute;
    final t = quietTo.hour * 60 + quietTo.minute;
    if (f == t) return false;
    return f < t ? (m >= f && m < t) : (m >= f || m < t);
  }

  // --- small comforts ------------------------------------------------------------
  /// Vibrations are off unless the user turns them on.
  bool get vibrations => _p.getBool('vibrations') ?? false;
  Future<void> setVibrations(bool v) async {
    await _p.setBool('vibrations', v);
    notifyListeners();
  }

  bool get allowSideways => _p.getBool('allowSideways') ?? false;
  Future<void> setAllowSideways(bool v) async {
    await _p.setBool('allowSideways', v);
    notifyListeners();
  }

  Future<void> _setInt(String k, int v) async {
    await _p.setInt(k, v);
    notifyListeners();
  }

  // --- what she talks about ---------------------------------------------------
  bool get romanticLines => _p.getBool('romanticLines') ?? true;
  Future<void> setRomanticLines(bool v) async {
    await _p.setBool('romanticLines', v);
    notifyListeners();
  }

  /// Hides heavier topics, like MAS's sensitive mode.
  bool get sensitiveMode => _p.getBool('sensitiveMode') ?? false;
  Future<void> setSensitiveMode(bool v) async {
    await _p.setBool('sensitiveMode', v);
    notifyListeners();
  }

  bool get tourDone => _p.getBool('tourDone') ?? false;
  Future<void> setTourDone() => _p.setBool('tourDone', true);

  /// "Show the tour again": the next greeting starts the tour.
  Future<void> resetTour() async {
    await _p.setBool('tourDone', false);
    notifyListeners();
  }

  // --- widget ---------------------------------------------------------------------
  WidgetStyle get widgetStyle =>
      WidgetStyle.values[(_p.getInt('widgetStyle') ?? 0).clamp(0, 1)];
  Future<void> setWidgetStyle(WidgetStyle v) => _setInt('widgetStyle', v.index);

  WidgetText get widgetText =>
      WidgetText.values[(_p.getInt('widgetText') ?? 0).clamp(0, 2)];
  Future<void> setWidgetText(WidgetText v) => _setInt('widgetText', v.index);

  /// How long the widget shows a line when set to "for a while".
  int get widgetSeconds => _p.getInt('widgetSeconds') ?? 30;
  Future<void> setWidgetSeconds(int v) => _setInt('widgetSeconds', v);

  // --- battery saver ----------------------------------------------------------------
  /// Fewer animations when the battery is low (on by default).
  bool get batterySaver => _p.getBool('batterySaver') ?? true;
  Future<void> setBatterySaver(bool v) async {
    await _p.setBool('batterySaver', v);
    notifyListeners();
  }

  /// Set by the app while the phone's battery is low.
  bool lowBattery = false;
  bool get calmAnimations => batterySaver && lowBattery;

  // --- backup, restore, delete -------------------------------------------------------
  /// All settings as text, for a backup file. History is included.
  String exportBackup() {
    final m = <String, Object?>{};
    for (final k in _p.getKeys()) {
      if (k.startsWith('bag_')) continue; // shuffle state, not needed
      m[k] = _p.get(k);
    }
    return const JsonEncoder.withIndent(' ')
        .convert({'app': 'MyMonika', 'backup': 1, 'settings': m});
  }

  /// Restore a backup made by [exportBackup]. Returns false if the file
  /// isn't a MyMonika backup.
  Future<bool> importBackup(String text) async {
    try {
      final j = jsonDecode(text) as Map;
      if (j['app'] != 'MyMonika') return false;
      final m = Map<String, dynamic>.from(j['settings'] as Map);
      for (final e in m.entries) {
        final v = e.value;
        if (v is bool) {
          await _p.setBool(e.key, v);
        } else if (v is int) {
          await _p.setInt(e.key, v);
        } else if (v is double) {
          await _p.setDouble(e.key, v);
        } else if (v is String) {
          await _p.setString(e.key, v);
        } else if (v is List) {
          await _p.setStringList(e.key, v.map((x) => '$x').toList());
        }
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Forget everything; the app starts fresh with the first-run notice.
  Future<void> deleteAll() async {
    await _p.clear();
    notifyListeners();
  }

  // --- history -------------------------------------------------------------------
  static const historyMax = 300;

  List<SaidLine> get history {
    final raw = _p.getString('history');
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => SaidLine.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _saveHistory(List<SaidLine> l) =>
      _p.setString('history', jsonEncode([for (final e in l) e.toJson()]));

  Future<void> addToHistory(String text) async {
    final l = history..add(SaidLine(text, DateTime.now()));
    // keep favourites, drop the oldest others
    while (l.length > historyMax) {
      final i = l.indexWhere((e) => !e.favourite);
      if (i < 0) break;
      l.removeAt(i);
    }
    await _saveHistory(l);
  }

  Future<void> toggleFavourite(int i) async {
    final l = history;
    l[i].favourite = !l[i].favourite;
    await _saveHistory(l);
    notifyListeners();
  }

  // --- small storage for the line picker ----------------------------------
  String? getRaw(String k) => _p.getString(k);
  Future<void> setRaw(String k, String v) => _p.setString(k, v);
}
