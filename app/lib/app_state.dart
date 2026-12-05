// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which sky to show behind Monika.
enum TimeMode { auto, sunrise, day, sunset, night }

/// Light or dark look. [dayNight] turns dark at night, like MAS's
/// day/night interface option.
enum UiMode { phone, light, dark, dayNight }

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

  // --- outfit slots and expression presets --------------------------------
  static const slotCount = 5;

  /// Names of saved outfits; empty string = empty slot.
  List<String> get outfitSlots {
    final l = _p.getStringList('outfitSlots') ?? const [];
    return List.generate(slotCount, (i) => i < l.length ? l[i] : '');
  }

  Future<void> setOutfitSlot(int i, String name) async {
    final l = outfitSlots;
    l[i] = name.trim();
    await _p.setStringList('outfitSlots', l);
    notifyListeners();
  }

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

  // --- small storage for the line picker ----------------------------------
  String? getRaw(String k) => _p.getString(k);
  Future<void> setRaw(String k, String v) => _p.setString(k, v);
}
