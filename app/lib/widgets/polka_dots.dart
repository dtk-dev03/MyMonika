// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Slowly drifting polka-dot background, drawn in code.
class PolkaDotBackground extends StatefulWidget {
  const PolkaDotBackground({super.key, required this.child});
  final Widget child;

  @override
  State<PolkaDotBackground> createState() => _PolkaDotBackgroundState();
}

class _PolkaDotBackgroundState extends State<PolkaDotBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.white),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(
              painter: _DotsPainter(reduce ? 0 : _c.value),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.t);
  final double t;
  static const spacing = 48.0;
  static const radius = 11.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = MmColors.pinkPale;
    final shift = t * spacing;
    var row = 0;
    for (var y = -spacing; y < size.height + spacing; y += spacing / 2) {
      final xOff = row.isEven ? 0.0 : spacing / 2;
      for (var x = -spacing; x < size.width + spacing; x += spacing) {
        canvas.drawCircle(
            Offset(x + xOff + shift, y + shift / 2), radius, paint);
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.t != t;
}
