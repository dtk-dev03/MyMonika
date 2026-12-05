// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A dialogue box in the style of the game: name tag, soft pink box,
/// text that types itself out, and a small bouncing arrow when done.
class MonikaTextbox extends StatefulWidget {
  const MonikaTextbox({
    super.key,
    required this.text,
    this.speaker = 'Monika',
    this.onNext,
  });

  final String text;
  final String speaker;
  final VoidCallback? onNext;

  @override
  State<MonikaTextbox> createState() => _MonikaTextboxState();
}

class _MonikaTextboxState extends State<MonikaTextbox>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  int _shown = 0;
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  bool get _done => _shown >= widget.text.length;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(MonikaTextbox old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _start();
  }

  void _start() {
    _timer?.cancel();
    _shown = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 28), (t) {
      if (!mounted) return;
      setState(() => _shown++);
      if (_done) t.cancel();
    });
  }

  void _tap() {
    if (!_done) {
      _timer?.cancel();
      setState(() => _shown = widget.text.length);
    } else {
      widget.onNext?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.text.substring(0, _shown.clamp(0, widget.text.length));
    return Semantics(
      label: '${widget.speaker}: ${widget.text}',
      button: true,
      child: GestureDetector(
        onTap: _tap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 18),
              constraints: const BoxConstraints(minHeight: 120),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xF2FFFFFF), Color(0xF2FFE6F4)],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MmColors.pink, width: 3),
                boxShadow: const [
                  BoxShadow(color: Color(0x33BB5599), blurRadius: 10),
                ],
              ),
              child: ExcludeSemantics(
                child: Text(visible,
                    style: const TextStyle(
                        fontSize: 17, height: 1.35, color: MmColors.text)),
              ),
            ),
            Positioned(
              left: 18,
              top: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                decoration: BoxDecoration(
                  color: MmColors.pinkLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: MmColors.pink, width: 3),
                ),
                child: ExcludeSemantics(
                  child: Text(widget.speaker,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          shadows: [
                            Shadow(color: MmColors.pink, blurRadius: 2),
                            Shadow(
                                color: MmColors.pink,
                                offset: Offset(1, 1),
                                blurRadius: 1),
                          ])),
                ),
              ),
            ),
            if (_done)
              Positioned(
                right: 16,
                bottom: 6,
                child: AnimatedBuilder(
                  animation: _bob,
                  builder: (_, child) => Transform.translate(
                      offset: Offset(0, _bob.value * 4), child: child),
                  child: const Icon(Icons.arrow_drop_down,
                      color: MmColors.pink, size: 28),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
