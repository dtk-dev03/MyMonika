// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';

/// Monika's room, filling the whole screen: wall, a big window with the
/// sky for the time of day, and her desk at the bottom.
/// Until her sprites can be used, a placeholder sits in her spot
/// (the outline of Timo's logo, where her head would be).
class RoomScene extends StatelessWidget {
  const RoomScene({
    super.key,
    required this.sky,
    required this.distance,
    required this.placeholderText,
    this.onHeadTap,
    this.onBodyTap,
  });

  final TimeMode sky;
  final Distance distance;
  final String placeholderText;
  final VoidCallback? onHeadTap;
  final VoidCallback? onBodyTap;

  static const skies = {
    TimeMode.sunrise: [Color(0xFFFFB99A), Color(0xFFFFE4D6)],
    TimeMode.day: [Color(0xFF8CC8F5), Color(0xFFDDF0FF)],
    TimeMode.sunset: [Color(0xFF9A6CC0), Color(0xFFFFA987)],
    TimeMode.night: [Color(0xFF141936), Color(0xFF34396A)],
  };

  @override
  Widget build(BuildContext context) {
    final night = sky == TimeMode.night;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final wide = w > h;
      // The desk edge sits a bit below the middle; on wide screens lower.
      final deskTop = h * (wide ? 0.70 : 0.64);
      // How much of the width Monika takes, by Distance.
      final scale = const {
        Distance.close: 1.05,
        Distance.normal: 0.82,
        Distance.far: 0.62,
      }[distance]!;
      final mw = (wide ? h * 0.9 : w) * scale;
      final mh = mw * 1.15;
      final left = (w - mw) / 2;
      final top = deskTop - mh * 0.78; // her lower body is behind the desk

      return Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: _WallPainter(sky: sky, deskTop: deskTop, wide: wide)),
        // Monika's spot
        Positioned(
          left: left,
          top: top,
          width: mw,
          height: mh,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => d.localPosition.dy < mh * 0.35
                ? onHeadTap?.call()
                : onBodyTap?.call(),
            child: _Placeholder(night: night),
          ),
        ),
        // Desk in front of her
        Positioned(
          left: 0,
          right: 0,
          top: deskTop,
          bottom: 0,
          child: CustomPaint(painter: _DeskPainter(night: night)),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: deskTop + 14,
          child: Text(
            placeholderText,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12,
                color: night ? Colors.white60 : const Color(0x99FFFFFF)),
          ),
        ),
      ]);
    });
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.night});
  final bool night;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: night ? 0.55 : 0.8,
      child: Column(children: [
        Expanded(
          flex: 5,
          child: Image.asset('assets/logo-transparent.png',
              fit: BoxFit.contain, semanticLabel: 'Monika'),
        ),
        const Spacer(flex: 3),
      ]),
    );
  }
}

class _WallPainter extends CustomPainter {
  _WallPainter({required this.sky, required this.deskTop, required this.wide});
  final TimeMode sky;
  final double deskTop;
  final bool wide;

  @override
  void paint(Canvas c, Size s) {
    final night = sky == TimeMode.night;
    // wall
    c.drawRect(Offset.zero & s,
        Paint()..color = night ? const Color(0xFF3A3046) : const Color(0xFFF4E9EE));
    // window
    final pad = s.width * (wide ? 0.12 : 0.07);
    final win = Rect.fromLTRB(pad, s.height * 0.06, s.width - pad, deskTop - s.height * 0.04);
    final colors = RoomScene.skies[sky] ?? RoomScene.skies[TimeMode.day]!;
    c.drawRRect(
        RRect.fromRectAndRadius(win, const Radius.circular(6)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(win));
    if (night) {
      final star = Paint()..color = Colors.white70;
      for (final p in const [
        Offset(.15, .1), Offset(.32, .25), Offset(.7, .12), Offset(.86, .3),
        Offset(.55, .07), Offset(.24, .42), Offset(.8, .5),
      ]) {
        c.drawCircle(
            Offset(win.left + p.dx * win.width, win.top + p.dy * win.height), 1.8, star);
      }
    }
    // frame
    final frame = Paint()
      ..color = night ? const Color(0xFF8A7F9E) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.022;
    c.drawRRect(RRect.fromRectAndRadius(win, const Radius.circular(6)), frame);
    c.drawLine(Offset(win.center.dx, win.top), Offset(win.center.dx, win.bottom), frame);
    c.drawLine(Offset(win.left, win.top + win.height * 0.45),
        Offset(win.right, win.top + win.height * 0.45), frame);
  }

  @override
  bool shouldRepaint(_WallPainter o) =>
      o.sky != sky || o.deskTop != deskTop || o.wide != wide;
}

class _DeskPainter extends CustomPainter {
  _DeskPainter({required this.night});
  final bool night;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s,
        Paint()..color = night ? const Color(0xFF4E3B4A) : const Color(0xFFB98A6E));
    c.drawRect(Rect.fromLTWH(0, 0, s.width, 10),
        Paint()..color = night ? const Color(0xFF6B5266) : const Color(0xFFD6A88C));
  }

  @override
  bool shouldRepaint(_DeskPainter o) => o.night != night;
}
