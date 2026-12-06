// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'polka_dots.dart';

/// A dialogue box in the style of the game: a pink box with soft polka
/// dots, a name tag on top, white outlined text that types itself out,
/// and a small arrow when the line is finished.
class MonikaTextbox extends StatefulWidget {
  const MonikaTextbox({
    super.key,
    required this.text,
    this.speaker = 'Monika',
    this.onNext,
    this.msPerLetter = 28,
    this.menu,
    this.choices = const [],
    this.onChoice,
  });

  /// Answer buttons, shown when the question has finished typing.
  final List<String> choices;
  final ValueChanged<int>? onChoice;

  final String text;
  final String speaker;
  final VoidCallback? onNext;

  /// 0 = show the whole line at once.
  final int msPerLetter;

  /// Small menu row inside the box, like DDLC's quick menu.
  final Widget? menu;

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
    if (widget.msPerLetter <= 0 ||
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures
            .disableAnimations) {
      _shown = widget.text.length;
      return;
    }
    _shown = 0;
    _timer = Timer.periodic(Duration(milliseconds: widget.msPerLetter), (t) {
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
    final p = MmPalette.of(context);
    final visible =
        widget.text.substring(0, _shown.clamp(0, widget.text.length));
    // Reserve space for the full line so the box doesn't jump while typing.
    final style = TextStyle(
        fontFamily: MmFonts.text, fontSize: 17, height: 1.35, letterSpacing: 0.2);
    return Semantics(
      label: '${widget.speaker}: ${widget.text.replaceAll('*', '')}',
      button: true,
      child: GestureDetector(
        onTap: _tap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 22),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.boxTop, p.boxBottom],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.boxBorder, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 8),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: DotsPainter(color: p.boxDot, spacing: 56, radius: 13),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                      18, 24, 18, widget.menu == null ? 26 : 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Stack(children: [
                          Opacity(
                              opacity: 0,
                              child: _Dialogue(widget.text, style, p)),
                          _Dialogue(visible, style, p),
                        ]),
                      ),
                      if (_done && widget.choices.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < widget.choices.length; i++)
                              Material(
                                color: Colors.white,
                                shape: StadiumBorder(
                                    side: BorderSide(color: p.accent, width: 2)),
                                child: InkWell(
                                  customBorder: const StadiumBorder(),
                                  onTap: () => widget.onChoice?.call(i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 6),
                                    child: Text(widget.choices[i],
                                        style: TextStyle(
                                            color: p.accent,
                                            fontWeight: FontWeight.w800)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (widget.menu != null) ...[
                        const SizedBox(height: 10),
                        widget.menu!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 22,
              top: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 3),
                decoration: BoxDecoration(
                  color: p.boxTop,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10), bottom: Radius.circular(4)),
                  border: Border.all(color: p.boxBorder, width: 2),
                ),
                child: ExcludeSemantics(
                  child: OutlinedLabel(widget.speaker, size: 19),
                ),
              ),
            ),
            if (_done && widget.choices.isEmpty)
              Positioned(
                right: 14,
                bottom: widget.menu == null ? 8 : 34,
                child: AnimatedBuilder(
                  animation: _bob,
                  builder: (_, child) => Transform.translate(
                      offset: Offset(_bob.value * 3, 0), child: child),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 22),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// White dialogue text with a dark outline, like the game.
class _Dialogue extends StatelessWidget {
  const _Dialogue(this.text, this.style, this.p);
  final String text;
  final TextStyle style;
  final MmPalette p;

  /// *Words like this* are shown in italics (book and poem titles).
  static List<TextSpan> _spans(String text, TextStyle base) {
    final parts = text.split('*');
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(
              text: parts[i],
              style: i.isOdd ? base.copyWith(fontStyle: FontStyle.italic) : base),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final outline = style.copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeJoin = StrokeJoin.round
          ..color = p.dialogueOutline);
    final fill = style.copyWith(color: Colors.white);
    return Stack(children: [
      Text.rich(TextSpan(children: _spans(text, outline))),
      Text.rich(TextSpan(children: _spans(text, fill))),
    ]);
  }
}
