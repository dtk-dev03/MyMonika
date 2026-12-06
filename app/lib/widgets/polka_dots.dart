// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Big, slowly drifting polka dots, drawn in code.
class PolkaDotBackground extends StatefulWidget {
  const PolkaDotBackground({super.key, required this.child});
  final Widget child;

  /// Set by the app when the battery saver wants fewer animations.
  static bool calm = false;

  @override
  State<PolkaDotBackground> createState() => _PolkaDotBackgroundState();
}

class _PolkaDotBackgroundState extends State<PolkaDotBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = MmPalette.of(context);
    final still = MediaQuery.of(context).disableAnimations ||
        PolkaDotBackground.calm;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: p.background),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: DotsPainter(
                  color: p.dot, t: still ? 0 : _c.value, spacing: 120, radius: 26),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// Staggered polka-dot grid; also used inside the textbox.
class DotsPainter extends CustomPainter {
  DotsPainter({
    required this.color,
    this.t = 0,
    this.spacing = 120,
    this.radius = 26,
  });

  final Color color;
  final double t, spacing, radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final shift = t * spacing;
    var row = 0;
    for (var y = -spacing; y < size.height + spacing; y += spacing / 2) {
      final xOff = row.isEven ? 0.0 : spacing / 2;
      for (var x = -spacing; x < size.width + spacing; x += spacing) {
        canvas.drawCircle(Offset(x + xOff + shift, y + shift / 2), radius, paint);
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(DotsPainter old) =>
      old.t != t || old.color != color || old.spacing != spacing;
}
