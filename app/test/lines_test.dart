import 'package:flutter_test/flutter_test.dart';
import 'package:mymonika/app_state.dart';
import 'package:mymonika/lines.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(AppState, Lines)> setup([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    final s = await AppState.load();
    return (s, await Lines.load(s));
  }

  test('ordinals', () {
    expect(Lines.ordinal(1), '1st');
    expect(Lines.ordinal(2), '2nd');
    expect(Lines.ordinal(3), '3rd');
    expect(Lines.ordinal(4), '4th');
    expect(Lines.ordinal(11), '11th');
    expect(Lines.ordinal(22), '22nd');
  });

  test('Monika birthday is 22 September', () {
    expect(Lines.isMonikaBirthday(DateTime(2026, 9, 22)), isTrue);
    expect(Lines.isMonikaBirthday(DateTime(2026, 9, 23)), isFalse);
  });

  test('every situation has lines and placeholders get filled', () async {
    final (s, lines) = await setup({'playerName': 'Alex'});
    for (final k in ['first_start', 'good_morning', 'headpat', 'easter_egg',
        'monika_birthday_button', 'yearly_anniversary']) {
      expect(lines.has(k), isTrue, reason: k);
    }
    expect(lines.fill('Hi {player}!'), 'Hi Alex!');
    expect(lines.fill('{event} soon', extra: {'event': 'Exam'}), 'Exam soon');
  });

  test('lines do not repeat until all were shown', () async {
    final (_, lines) = await setup();
    final seen = <String>{};
    for (var i = 0; i < 10; i++) {
      seen.add(lines.pick('headpat'));
    }
    expect(seen.length, 10);
  });

  test('opening situation picks special days', () async {
    final (_, lines) = await setup();
    expect(lines.openingSituation(firstStart: true), 'first_start');
    expect(lines.openingSituation(firstStart: false, now: DateTime(2026, 12, 25, 10)), 'christmas');
    expect(lines.openingSituation(firstStart: false, now: DateTime(2026, 9, 22, 10)), 'monika_birthday');
    expect(lines.openingSituation(firstStart: false, now: DateTime(2026, 3, 3, 2)), 'very_late');
  });
}
