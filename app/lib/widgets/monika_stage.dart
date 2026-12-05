// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';

/// The window, sky and desk where Monika will sit.
/// For now a placeholder (the logo) sits in her spot; her sprites are
/// added once the MAS team has given permission.
class MonikaStage extends StatelessWidget {
  const MonikaStage({
    super.key,
    required this.sky,
    required this.placeholderText,
    this.onHeadTap,
    this.onCheekTap,
  });

  final TimeMode sky;
  final String placeholderText;
  final VoidCallback? onHeadTap;
  final VoidCallback? onCheekTap;

  static const _skies = {
    TimeMode.sunrise: [Color(0xFFFFC3A0), Color(0xFFFFE4D6)],
    TimeMode.day: [Color(0xFFA8D8FF), Color(0xFFE3F3FF)],
    TimeMode.sunset: [Color(0xFFB07BC8), Color(0xFFFFA987)],
    TimeMode.night: [Color(0xFF1B2140), Color(0xFF3B3F6E)],
  };

  @override
  Widget build(BuildContext context) {
    final colors = _skies[sky] ?? _skies[TimeMode.day]!;
    final night = sky == TimeMode.night;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: MmPalette.of(context).accent, width: 3),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(builder: (context, box) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) {
              if (d.localPosition.dy < box.maxHeight * 0.38) {
                onHeadTap?.call();
              } else {
                onCheekTap?.call();
              }
            },
            child: Stack(fit: StackFit.expand, children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                  ),
                ),
              ),
              CustomPaint(painter: _RoomPainter(night: night)),
              // Placeholder where Monika will be drawn.
              Align(
                alignment: const Alignment(0, -0.15),
                child: FractionallySizedBox(
                  widthFactor: 0.42,
                  child: Opacity(
                    opacity: night ? 0.8 : 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset('assets/logo.png',
                          semanticLabel: 'MyMonika'),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Text(
                  placeholderText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: night ? Colors.white70 : MmPalette.of(context).text,
                  ),
                ),
              ),
            ]),
          );
        }),
      ),
    );
  }
}

/// A plain window frame and desk, drawn in code.
class _RoomPainter extends CustomPainter {
  _RoomPainter({required this.night});
  final bool night;

  @override
  void paint(Canvas canvas, Size s) {
    final frame = Paint()
      ..color = night ? const Color(0xFF8A7F9E) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.02;
    // window cross
    canvas.drawLine(Offset(s.width / 2, 0), Offset(s.width / 2, s.height * 0.72), frame);
    canvas.drawLine(Offset(0, s.height * 0.36), Offset(s.width, s.height * 0.36), frame);
    if (night) {
      final star = Paint()..color = Colors.white70;
      for (final p in const [
        Offset(.12, .1), Offset(.3, .22), Offset(.68, .08), Offset(.85, .25), Offset(.55, .3)
      ]) {
        canvas.drawCircle(Offset(p.dx * s.width, p.dy * s.height), 2, star);
      }
    }
    // desk
    final desk = Paint()
      ..color = night ? const Color(0xFF4E3B4A) : const Color(0xFFB98A6E);
    canvas.drawRect(Rect.fromLTWH(0, s.height * 0.72, s.width, s.height * 0.28), desk);
    final edge = Paint()
      ..color = night ? const Color(0xFF6B5266) : const Color(0xFFD6A88C);
    canvas.drawRect(Rect.fromLTWH(0, s.height * 0.72, s.width, s.height * 0.04), edge);
  }

  @override
  bool shouldRepaint(_RoomPainter old) => old.night != night;
}
