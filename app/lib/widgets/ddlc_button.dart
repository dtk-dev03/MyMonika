// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A menu entry in the game's style: white text with a pink outline,
/// no box around it. [filled] gives it a soft pink pill for emphasis.
class MmButton extends StatelessWidget {
  const MmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = false,
    this.size = 22,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = MmPalette.of(context);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? p.accentSoft : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          splashColor: p.accentSoft,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: p.accent, size: size * 0.9),
                    const SizedBox(width: 6),
                  ],
                  Flexible(child: OutlinedLabel(label, size: size)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A settings section: an outlined heading over a soft see-through panel.
class MmCard extends StatelessWidget {
  const MmCard({super.key, required this.child, this.title});
  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final p = MmPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 4),
              child: Semantics(
                header: true,
                child: OutlinedLabel(title!, size: 24, align: TextAlign.left),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: p.panel,
              borderRadius: BorderRadius.circular(14),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A toggle like the game's settings: handwritten label, an "X" in
/// front when it's on, pink when on and grey when off.
class MmCheck extends StatelessWidget {
  const MmCheck({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MmPalette.of(context);
    final color = selected ? p.accent : p.muted;
    return Semantics(
      checked: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 26,
                  child: Text(selected ? '✕' : '',
                      style: TextStyle(color: color, fontSize: 20)),
                ),
                Flexible(
                  child: Text(label,
                      style: TextStyle(
                          fontFamily: MmFonts.hand, fontSize: 22, color: color)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
