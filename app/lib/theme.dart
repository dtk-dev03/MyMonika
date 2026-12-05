// MyMonika - I'm going to take you somewhere
// Copyright (C) 2026 Timo Deckler (dtk-dev03)
// Licensed under GPL-3.0. See LICENSE in the project root.

import 'package:material_ui/material_ui.dart';

/// Colours inspired by the game's menus. Everything is drawn in code;
/// no files from the game are used.
class MmColors {
  static const pink = Color(0xFFBB5599); // outlines, name tag
  static const pinkLight = Color(0xFFFFBDE1);
  static const pinkPale = Color(0xFFFFE6F4); // polka dots
  static const pinkIcon = Color(0xFFF9B9D3); // Timo's logo background
  static const paper = Color(0xFFFFF7FB);
  static const text = Color(0xFF4A2B3E);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: MmColors.pink,
    primary: MmColors.pink,
    surface: MmColors.paper,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: MmColors.pink,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: MmColors.pink,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? MmColors.pink : Colors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? MmColors.pinkLight
            : Colors.grey.shade300,
      ),
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: MmColors.text, fontSize: 16),
      bodyLarge: TextStyle(color: MmColors.text, fontSize: 17),
    ),
  );
}

/// White text with a pink outline, like the game's menu buttons.
class OutlinedLabel extends StatelessWidget {
  const OutlinedLabel(this.text, {super.key, this.size = 24});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: size, fontWeight: FontWeight.w900);
    return Stack(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size / 5
              ..strokeJoin = StrokeJoin.round
              ..color = MmColors.pink,
          ),
        ),
        Text(text,
            textAlign: TextAlign.center,
            style: base.copyWith(color: Colors.white)),
      ],
    );
  }
}
