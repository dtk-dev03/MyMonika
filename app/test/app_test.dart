import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mymonika/app_state.dart';
import 'package:mymonika/lines.dart';
import 'package:mymonika/main.dart';
import 'package:mymonika/screens/pack_needed_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('first start shows the fan notice, then the pack screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppState.load();
    final lines = await Lines.load(s);
    await tester.pumpWidget(
        MyMonikaApp(state: s, lines: lines, watchBattery: false));
    await tester.pump();
    expect(find.text('Before we start'), findsWidgets);
    expect(find.textContaining('ddlc.moe'), findsOneWidget);

    await tester.ensureVisible(find.text('I understand').first);
    await tester.pump();
    await tester.tap(find.text('I understand').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The normal app asks for the Monika pack before anything else.
    expect(find.byType(PackNeededScreen), findsOneWidget);
    expect(find.text('Before we start'), findsNothing);
    expect(s.noticeAccepted, isTrue);

    // Remove the app so its timers stop before the test ends.
    await tester.pumpWidget(const SizedBox());
  });
}
