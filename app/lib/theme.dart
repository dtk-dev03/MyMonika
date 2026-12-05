// MyMonika - I'm going to take you somewhere
// Copyright (C) 2026 Timo Deckler (dtk-dev03)
// Licensed under GPL-3.0. See LICENSE in the project root.

import 'package:material_ui/material_ui.dart';

/// Font families, set by GameFonts at start-up. null = the phone's font.
/// The game's own fonts come from the user's Monika pack; the testing
/// build falls back to free lookalikes (Fredoka, Nunito, Gaegu).
class MmFonts {
  static String? title; // like the game's menus and name tags
  static String? text; // like the game's dialogue
  static String? hand; // like the game's settings options
}

/// Colours for light and dark mode, inspired by the game's menus.
/// Everything is drawn in code; no files from the game are used.
@immutable
class MmPalette extends ThemeExtension<MmPalette> {
  const MmPalette({
    required this.background,
    required this.dot,
    required this.accent,
    required this.accentSoft,
    required this.side,
    required this.text,
    required this.muted,
    required this.panel,
    required this.boxTop,
    required this.boxBottom,
    required this.boxDot,
    required this.boxBorder,
    required this.dialogueOutline,
  });

  final Color background, dot, accent, accentSoft, side, text, muted, panel;
  final Color boxTop, boxBottom, boxDot, boxBorder, dialogueOutline;

  static const light = MmPalette(
    background: Color(0xFFFFF3F8),
    dot: Color(0xFFFFDDEC),
    accent: Color(0xFFBB5599),
    accentSoft: Color(0xFFFFBDE1),
    side: Color(0xFFFFD1E6),
    text: Color(0xFF4A2B3E),
    muted: Color(0xFF9A8A93),
    panel: Color(0xCCFFFFFF),
    boxTop: Color(0xF0FFE3F1),
    boxBottom: Color(0xF0FFB8DA),
    boxDot: Color(0x33FF8CC6),
    boxBorder: Colors.white,
    dialogueOutline: Color(0xFF523140),
  );

  static const dark = MmPalette(
    background: Color(0xFF2A1F27),
    dot: Color(0xFF51293F),
    accent: Color(0xFFE07CB4),
    accentSoft: Color(0xFF8E4A73),
    side: Color(0xFF45313F),
    text: Color(0xFFEDE3E9),
    muted: Color(0xFFA894A0),
    panel: Color(0xCC3A2A35),
    boxTop: Color(0xF04F3446),
    boxBottom: Color(0xF0703E5D),
    boxDot: Color(0x33E07CB4),
    boxBorder: Color(0xFFE07CB4),
    dialogueOutline: Color(0xFF1E141B),
  );

  static MmPalette of(BuildContext context) =>
      Theme.of(context).extension<MmPalette>() ?? light;

  @override
  MmPalette copyWith() => this;

  @override
  MmPalette lerp(MmPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? MmPalette.dark : MmPalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
    primary: p.accent,
    surface: brightness == Brightness.dark ? const Color(0xFF3A2A35) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: MmFonts.text,
    scaffoldBackgroundColor: p.background,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: p.accent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          fontFamily: MmFonts.title, fontSize: 24, color: p.accent),
    ),
    textTheme: TextTheme(
      bodyMedium: TextStyle(color: p.text, fontSize: 16),
      bodyLarge: TextStyle(color: p.text, fontSize: 17),
      titleMedium: TextStyle(color: p.text),
    ),
    listTileTheme: ListTileThemeData(textColor: p.text, iconColor: p.accent),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: p.muted),
      focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.accent, width: 2)),
    ),
  );
}

/// Text with a thick outline: white with a pink outline for titles,
/// like the game's menu buttons and name tags.
class OutlinedLabel extends StatelessWidget {
  const OutlinedLabel(
    this.text, {
    super.key,
    this.size = 24,
    this.fill = Colors.white,
    this.outline,
    this.family,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final Color fill;
  final Color? outline;
  final String? family;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final p = MmPalette.of(context);
    final base = TextStyle(
        fontSize: size,
        fontFamily: family ?? MmFonts.title,
        fontWeight: (family ?? MmFonts.title) == null ? FontWeight.w900 : FontWeight.w600,
        height: 1.2);
    return Stack(
      children: [
        Text(
          text,
          textAlign: align,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size / 4.5
              ..strokeJoin = StrokeJoin.round
              ..color = outline ?? p.accent,
          ),
        ),
        Text(text, textAlign: align, style: base.copyWith(color: fill)),
      ],
    );
  }
}
