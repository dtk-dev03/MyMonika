// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0
// Monika's lines themselves (assets/lines/*.json) are written by
// Timo Deckler and licensed CC BY-NC-SA 4.0.

import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import 'app_state.dart';

/// One answer button and Monika's reply to it.
class Choice {
  const Choice(this.label, this.response);
  final String label;
  final String response;
}

/// Something Monika says: a plain line, or a question with answer buttons.
class Said {
  const Said(this.id, this.text, [this.choices = const []]);
  final String id;
  final String text;
  final List<Choice> choices;
  bool get isQuestion => choices.isNotEmpty;
}

/// Loads Monika's lines for one language and picks the right one.
/// Lines are not repeated until every line of that group was shown.
class Lines {
  Lines._(this._situations, this._chatter, this._state);

  final Map<String, List<Said>> _situations;
  final Map<String, List<Said>> _chatter;
  final AppState _state;
  final _rng = Random();

  /// Chatter topics hidden in sensitive mode (heavier or sadder themes).
  static const sensitiveTopics = {
    'player_quiet_thoughts_and_vulnerability',
    'chatter2_horror_and_psychological_stories',
    'chatter2_kafka_and_strange_stories',
  };

  /// Only said in the week before the user's birthday.
  static const birthdayOnly = {
    'player_remembering_encouragement_and_shared_moments_03',
  };

  static Future<Lines> load(AppState state, {String lang = 'en'}) async {
    Future<Map<String, dynamic>> read(String l) async => jsonDecode(
        await rootBundle.loadString('assets/lines/$l.json')) as Map<String, dynamic>;

    Map<String, dynamic> data;
    try {
      data = await read(lang);
    } catch (_) {
      data = await read('en');
    }

    Said parse(Map<String, dynamic> x) {
      final opts = (x['options'] as List? ?? const [])
          .map((o) => Choice(o['label'] as String, o['response'] as String))
          .toList();
      return Said(x['id'] as String,
          (x['text'] ?? x['question'] ?? '') as String, opts);
    }

    final situations = (data['lines'] as Map).map((k, v) => MapEntry(
        k as String,
        [for (final x in v as List) parse(Map<String, dynamic>.from(x as Map))]));
    final chatter = ((data['chatter'] ?? const {}) as Map).map((k, v) => MapEntry(
        k as String,
        [
          for (final x in (v as Map)['lines'] as List)
            parse(Map<String, dynamic>.from(x as Map))
        ]));
    return Lines._(situations, chatter, state);
  }

  bool has(String situation) => (_situations[situation] ?? const []).isNotEmpty;

  /// A line for [situation], with {player}, {days} etc. filled in.
  String pick(String situation, {Map<String, String> extra = const {}}) =>
      fill(pickSaid(situation)?.text ?? '…', extra: extra);

  /// Every line of [situation], filled in (e.g. for the widget).
  List<String> all(String situation) =>
      [for (final x in _situations[situation] ?? const <Said>[]) fill(x.text)];

  Said? pickSaid(String situation) =>
      _fromBag('s_$situation', _situations[situation] ?? const []);

  Said? _fromBag(String bagKey, List<Said> all) {
    if (all.isEmpty) return null;
    final key = 'bag_$bagKey';
    var bag = (jsonDecode(_state.getRaw(key) ?? '[]') as List).cast<int>()
      ..removeWhere((i) => i >= all.length);
    if (bag.isEmpty) bag = List.generate(all.length, (i) => i)..shuffle(_rng);
    final i = bag.removeLast();
    _state.setRaw(key, jsonEncode(bag));
    return all[i];
  }

  /// Something to chat about: Timo's chatter topics, plus the romantic
  /// groups when romantic lines are on. Respects sensitive mode and the
  /// birthday-only line. Picks a topic first, then a line from it.
  Said chatter({DateTime? now}) {
    final groups = <String, List<Said>>{};
    _chatter.forEach((topic, list) {
      if (_state.sensitiveMode && sensitiveTopics.contains(topic)) return;
      final ok = [
        for (final s in list)
          if (!birthdayOnly.contains(s.id) || _nearBirthday(now)) s
      ];
      if (ok.isNotEmpty) groups['c_$topic'] = ok;
    });
    if (_state.romanticLines) {
      _situations.forEach((k, v) {
        if (k.startsWith('love_') && v.isNotEmpty) groups['s_$k'] = v;
      });
    }
    if (groups.isEmpty) {
      return Said('', pick('drink_water'));
    }
    final keys = groups.keys.toList();
    final topic = keys[_rng.nextInt(keys.length)];
    final s = _fromBag(topic, groups[topic]!)!;
    return Said(s.id, fill(s.text), [
      for (final c in s.choices) Choice(c.label, fill(c.response)),
    ]);
  }

  bool _nearBirthday(DateTime? now) {
    final b = _state.playerBirthday;
    if (b == null) return false;
    final n = now ?? DateTime.now();
    var next = DateTime(n.year, b.month, b.day);
    if (next.isBefore(DateTime(n.year, n.month, n.day))) {
      next = DateTime(n.year + 1, b.month, b.day);
    }
    return next.difference(DateTime(n.year, n.month, n.day)).inDays <= 7;
  }

  String fill(String line, {Map<String, String> extra = const {}}) {
    final days = _state.daysTogether + 1;
    final years = _state.daysTogether ~/ 365;
    final values = <String, String>{
      'player': _state.playerName.isEmpty ? 'you' : _state.playerName,
      'days': '$days',
      'years': '$years',
      'nth': ordinal(years),
      ...extra,
    };
    return line.replaceAllMapped(
        RegExp(r'\{(\w+)\}'), (m) => values[m[1]] ?? m[0]!);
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

  // --- kisses -------------------------------------------------------------
  /// Kisses in a row → stage. Change the numbers here.
  static const kissStages = [
    (from: 1, stage: 1), // first kisses
    (from: 2, stage: 2), // repeated kisses (2-3)
    (from: 4, stage: 3), // too many kisses (4-5)
    (from: 6, stage: 4), // completely overwhelmed (6-7)
    (from: 8, stage: 5), // giving in (8+)
  ];

  /// The count starts over after this long without a kiss.
  static const kissReset = Duration(minutes: 5);

  static String kissSituation(int kissesInARow) {
    var stage = 1;
    for (final s in kissStages) {
      if (kissesInARow >= s.from) stage = s.stage;
    }
    return 'kiss_stage$stage';
  }

  // --- opening ------------------------------------------------------------
  /// Which situation fits best when the app is opened right now.
  String openingSituation({required bool firstStart, DateTime? now}) {
    final d = now ?? DateTime.now();
    if (firstStart) return 'first_start';

    final bday = _state.playerBirthday;
    if (bday != null && bday.month == d.month && bday.day == d.day) {
      return 'player_birthday';
    }
    if (isMonikaBirthday(d)) return 'monika_birthday';
    if (d.month == 12 && d.day >= 24 && d.day <= 26) return 'christmas';
    if ((d.month == 12 && d.day == 31) || (d.month == 1 && d.day == 1)) {
      return 'new_year';
    }
    if (d.month == 2 && d.day == 14) return 'valentines';
    if (d.month == 10 && d.day == 31) return 'halloween';

    final m = _milestone();
    if (m != null) return m;

    final last = _state.lastOpen;
    if (last != null) {
      final away = d.difference(last);
      if (away.inDays >= 7) return 'welcome_back_week';
      if (away.inDays >= 3) return 'welcome_back_3d';
      if (away.inHours >= 20) return 'welcome_back_1d';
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
        hit = y == 1 ? 'anniversary_1' : 'anniversary_yearly';
        _state.setRaw('milestones', [...done, id].join(','));
      }
    } else {
      for (final n in [100, 30, 7]) {
        if (days >= n && days < n + 7 && !done.contains('d$n')) {
          hit = 'together_$n';
          _state.setRaw('milestones', [...done, 'd$n'].join(','));
          break;
        }
      }
    }
    return hit;
  }

  /// The first-start tour, in order.
  static const tour = [
    'tour_welcome',
    'tour_room',
    'tour_talking',
    'tour_outfits',
    'tour_widgets',
    'tour_notifications',
    'tour_settings',
    'tour_goodbye',
  ];
}
