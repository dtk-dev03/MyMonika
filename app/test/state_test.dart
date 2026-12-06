import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mymonika/app_state.dart';
import 'package:mymonika/conversation.dart';
import 'package:mymonika/lines.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> fresh([Map<String, Object> v = const {}]) async {
    SharedPreferences.setMockInitialValues(v);
    return AppState.load();
  }

  test('quiet hours work across midnight', () async {
    final s = await fresh();
    await s.setQuiet(
        on: true,
        from: const TimeOfDay(hour: 22, minute: 0),
        to: const TimeOfDay(hour: 7, minute: 0));
    expect(s.isQuietNow(DateTime(2026, 1, 1, 23, 30)), isTrue);
    expect(s.isQuietNow(DateTime(2026, 1, 1, 6, 59)), isTrue);
    expect(s.isQuietNow(DateTime(2026, 1, 1, 12, 0)), isFalse);
    await s.setQuiet(on: false);
    expect(s.isQuietNow(DateTime(2026, 1, 1, 23, 30)), isFalse);
  });

  test('outfits have no limit', () async {
    final s = await fresh();
    for (var i = 0; i < 12; i++) {
      await s.addOutfit('Outfit $i');
    }
    expect(s.outfits.length, 12);
    await s.renameOutfit(0, 'School');
    await s.deleteOutfit(1);
    expect(s.outfits.first, 'School');
    expect(s.outfits.length, 11);
  });

  test('old outfit slots carry over', () async {
    final s = await fresh({'outfitSlots': ['Casual', '', 'Winter']});
    expect(s.outfits, ['Casual', 'Winter']);
  });

  test('history keeps favourites and stays small', () async {
    final s = await fresh();
    await s.addToHistory('keep me');
    await s.toggleFavourite(0);
    for (var i = 0; i < AppState.historyMax + 5; i++) {
      await s.addToHistory('line $i');
    }
    final h = s.history;
    expect(h.length, AppState.historyMax);
    expect(h.first.text, 'keep me');
    expect(h.first.favourite, isTrue);
  });

  test('vibrations are off by default', () async {
    expect((await fresh()).vibrations, isFalse);
  });

  test('textbox hides when she is done, continues when she has more',
      () async {
    final s = await fresh();
    final c = Conversation(s, await Lines.load(s));
    c.say(['one', 'two']);
    expect(c.current!.text, 'one');
    c.next();
    expect(c.current!.text, 'two');
    c.next();
    expect(c.talking, isFalse);
    c.dispose();
  });
}
