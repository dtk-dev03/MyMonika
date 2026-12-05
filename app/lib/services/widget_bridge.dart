// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:home_widget/home_widget.dart';

import '../app_state.dart';

/// Sends the current line and sky to the home-screen widget.
class WidgetBridge {
  static const androidName = 'MonikaWidgetProvider';

  static Future<void> update({required String line, required TimeMode sky}) async {
    try {
      await HomeWidget.saveWidgetData<String>('line', line);
      await HomeWidget.saveWidgetData<String>('sky', sky.name);
      await HomeWidget.updateWidget(androidName: androidName);
    } catch (_) {
      // No widget placed yet, or the platform has none: nothing to do.
    }
  }
}
