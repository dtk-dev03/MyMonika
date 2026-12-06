// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../app_state.dart';
import '../lines.dart';

/// Sends Monika's state to the home-screen widget.
class WidgetBridge {
  static const androidName = 'MonikaWidgetProvider';

  /// Widget settings, sky and the reactions for tapping her.
  static Future<void> sync(AppState s, Lines lines) async {
    await _safe(() async {
      await HomeWidget.saveWidgetData<String>('style', s.widgetStyle.name);
      await HomeWidget.saveWidgetData<String>('textMode', s.widgetText.name);
      await HomeWidget.saveWidgetData<int>('widgetSeconds', s.widgetSeconds);
      await HomeWidget.saveWidgetData<String>('sky', s.currentSky.name);
      await HomeWidget.saveWidgetData<String>(
          'tapLines', jsonEncode(lines.all('widget_tap')));
      await HomeWidget.updateWidget(androidName: androidName);
    });
  }

  /// Monika just said something in the app.
  static Future<void> showLine(AppState s, String line) async {
    await _safe(() async {
      final until = s.widgetText == WidgetText.forAWhile
          ? DateTime.now().millisecondsSinceEpoch + s.widgetSeconds * 1000
          : 0;
      await HomeWidget.saveWidgetData<String>('line', line);
      await HomeWidget.saveWidgetData<int>('lineUntil', until);
      await HomeWidget.saveWidgetData<bool>('tapShow', false);
      await HomeWidget.saveWidgetData<String>('sky', s.currentSky.name);
      await HomeWidget.updateWidget(androidName: androidName);
    });
  }

  static Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {
      // No widget placed, or the platform has none (browser): nothing to do.
    }
  }
}
