import 'package:flutter_test/flutter_test.dart';
import 'package:mymonika/app_state.dart';
import 'package:mymonika/lines.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(AppState, Lines)> setup([Map<String, Object> prefs = const {}, String lang = 'en']) async {
    SharedPreferences.setMockInitialValues(prefs);
    final s = await AppState.load();
    return (s, await Lines.load(s, lang: lang));
  }

  test('ordinals', () {
    expect(Lines.ordinal(1), '1st');
    expect(Lines.ordinal(2), '2nd');
    expect(Lines.ordinal(3), '3rd');
    expect(Lines.ordinal(11), '11th');
    expect(Lines.ordinal(22), '22nd');
  });

  test('every situation the app uses has lines, in every language', () async {
    const used = [
      'first_start', 'good_morning', 'good_afternoon', 'good_evening',
      'very_late', 'welcome_back_1d', 'welcome_back_3d', 'welcome_back_week',
      'player_birthday', 'monika_birthday', 'monika_birthday_button',
      'christmas', 'new_year', 'valentines', 'halloween', 'together_7',
      'together_30', 'together_100', 'anniversary_1', 'anniversary_yearly',
      'easter_egg_timo', 'headpat', 'cheek_poke', 'too_many_taps',
      'widget_tap', 'quiet_hours_start', 'tour_skipped', 'ask_alarm_set',
      'ask_event_added', 'ask_reminder_set', 'ask_reminder', 'drink_water',
      'kiss_stage1', 'kiss_stage2', 'kiss_stage3', 'kiss_stage4', 'kiss_stage5',
      ...Lines.tour,
    ];
    for (final lang in AppState.languages) {
      final (_, lines) = await setup(const {}, lang);
      for (final k in used) {
        expect(lines.has(k), isTrue, reason: '$lang: $k');
      }
    }
  });

  test('placeholders get filled', () async {
    final (_, lines) = await setup({'playerName': 'Alex'});
    expect(lines.fill('Hi {player}!'), 'Hi Alex!');
    expect(lines.fill('{event} soon', extra: {'event': 'Exam'}), 'Exam soon');
  });

  test('lines do not repeat until all were shown', () async {
    final (_, lines) = await setup();
    final n = lines.all('headpat').length;
    final seen = <String>{};
    for (var i = 0; i < n; i++) {
      seen.add(lines.pick('headpat'));
    }
    expect(seen.length, n);
  });

  test('kiss stages follow the number of kisses in a row', () {
    expect(Lines.kissSituation(1), 'kiss_stage1');
    expect(Lines.kissSituation(2), 'kiss_stage2');
    expect(Lines.kissSituation(3), 'kiss_stage2');
    expect(Lines.kissSituation(4), 'kiss_stage3');
    expect(Lines.kissSituation(6), 'kiss_stage4');
    expect(Lines.kissSituation(8), 'kiss_stage5');
    expect(Lines.kissSituation(20), 'kiss_stage5');
  });

  test('romantic lines off: chatter never uses them', () async {
    final (_, lines) = await setup({'romanticLines': false});
    for (var i = 0; i < 400; i++) {
      expect(lines.chatter().id.startsWith('love_'), isFalse);
    }
  });

  test('the birthday chatter line only comes near the birthday', () async {
    final (_, lines) = await setup({'bdayMonth': 6, 'bdayDay': 1});
    for (var i = 0; i < 600; i++) {
      expect(Lines.birthdayOnly.contains(
          lines.chatter(now: DateTime(2026, 1, 10)).id), isFalse);
    }
  });

  test('the lyrics question has matching answers', () async {
    final (_, lines) = await setup();
    Said? q;
    for (var i = 0; i < 3000 && q == null; i++) {
      final s = lines.chatter();
      if (s.id == 'chatter_music_and_piano_03') q = s;
    }
    expect(q, isNotNull);
    expect(q!.choices.first.label, 'Yes');
    expect(q.choices.first.response.toLowerCase(), contains('words'));
  });

  test('opening situation picks special days', () async {
    final (_, lines) = await setup();
    expect(lines.openingSituation(firstStart: true), 'first_start');
    expect(lines.openingSituation(firstStart: false, now: DateTime(2026, 12, 25, 10)), 'christmas');
    expect(lines.openingSituation(firstStart: false, now: DateTime(2026, 9, 22, 10)), 'monika_birthday');
    expect(lines.openingSituation(firstStart: false, now: DateTime(2026, 3, 3, 2)), 'very_late');
  });
}
