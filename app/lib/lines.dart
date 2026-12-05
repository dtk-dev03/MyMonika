// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0
// Monika's lines themselves (assets/lines/*.json) are written by
// Timo Deckler and licensed CC BY-NC-SA 4.0.

import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import 'app_state.dart';

/// Loads Monika's lines and picks one for a situation.
/// Lines are not repeated until every line of that situation was shown.
class Lines {
  Lines._(this._lines, this._state);
  final Map<String, List<String>> _lines;
  final AppState _state;
  final _rng = Random();

  static Future<Lines> load(AppState state, {String lang = 'en'}) async {
    Future<Map<String, List<String>>> read(String l) async {
      final raw = await rootBundle.loadString('assets/lines/$l.json');
      final m = (jsonDecode(raw) as Map)['lines'] as Map;
      return m.map((k, v) => MapEntry(k as String, List<String>.from(v as List)));
    }

    final en = await read('en');
    if (lang != 'en') {
      try {
        en.addAll(await read(lang)); // translated lines win, English fills gaps
      } catch (_) {/* no translation yet */}
    }
    return Lines._(en, state);
  }

  bool has(String situation) => (_lines[situation] ?? const []).isNotEmpty;

  /// A line for [situation], with {player}, {days} etc. filled in.
  String pick(String situation, {Map<String, String> extra = const {}}) {
    final all = _lines[situation] ?? const [];
    if (all.isEmpty) return '…';
    final key = 'bag_$situation';
    var bag = (jsonDecode(_state.getRaw(key) ?? '[]') as List).cast<int>()
      ..removeWhere((i) => i >= all.length);
    if (bag.isEmpty) bag = List.generate(all.length, (i) => i)..shuffle(_rng);
    final i = bag.removeLast();
    _state.setRaw(key, jsonEncode(bag));
    return fill(all[i], extra: extra);
  }

  String fill(String line, {Map<String, String> extra = const {}}) {
    final years = _state.daysTogether ~/ 365;
    final values = <String, String>{
      'player': _state.playerName.isEmpty ? 'you' : _state.playerName,
      'days': '${_state.daysTogether}',
      'years': '$years',
      'nth': ordinal(years),
      ...extra,
    };
    return line.replaceAllMapped(RegExp(r'\{(\w+)\}'),
        (m) => values[m[1]] ?? m[0]!);
  }

  static String ordinal(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
    switch (n % 10) {
      case 1:
        return '${n}st';
      case 2:
        return '${n}nd';
      case 3:
        return '${n}rd';
      default:
        return '${n}th';
    }
  }

  /// Is today Monika's birthday (22 September)?
  static bool isMonikaBirthday([DateTime? now]) {
    final d = now ?? DateTime.now();
    return d.month == 9 && d.day == 22;
  }

  /// Which situation fits best when the app is opened right now.
  String openingSituation({required bool firstStart, DateTime? now}) {
    final d = now ?? DateTime.now();
    if (firstStart) return 'first_start';

    final bday = _state.playerBirthday;
    if (bday != null && bday.month == d.month && bday.day == d.day) {
      return 'user_birthday';
    }
    if (isMonikaBirthday(d)) return 'monika_birthday';
    if (d.month == 12 && d.day >= 24 && d.day <= 26) return 'christmas';
    if ((d.month == 12 && d.day == 31) || (d.month == 1 && d.day == 1)) {
      return 'new_year';
    }
    if (d.month == 2 && d.day == 14) return 'valentines_day';
    if (d.month == 10 && d.day == 31) return 'halloween';

    final m = _milestone();
    if (m != null) return m;

    final last = _state.lastOpen;
    if (last != null) {
      final away = d.difference(last);
      if (away.inDays >= 7) return 'welcome_back_week';
      if (away.inDays >= 3) return 'welcome_back_3_days';
      if (away.inHours >= 20) return 'welcome_back_1_day';
    }

    final h = d.hour;
    if (h >= 0 && h < 4) return 'very_late';
    if (h < 12) return 'good_morning';
    if (h < 18) return 'good_afternoon';
    return 'good_evening';
  }

  /// A days-together milestone that has not been celebrated yet.
  String? _milestone() {
    final days = _state.daysTogether;
    final done = (_state.getRaw('milestones') ?? '').split(',');
    String? hit;
    if (days >= 365 && days % 365 < 7) {
      final y = days ~/ 365;
      final id = 'year$y';
      if (!done.contains(id)) {
        hit = y == 1 ? 'first_anniversary' : 'yearly_anniversary';
        _state.setRaw('milestones', [...done, id].join(','));
      }
    } else {
      for (final n in [100, 30, 7]) {
        if (days >= n && days < n + 7 && !done.contains('d$n')) {
          hit = 'days_$n';
          _state.setRaw('milestones', [...done, 'd$n'].join(','));
          break;
        }
      }
    }
    return hit;
  }
}
