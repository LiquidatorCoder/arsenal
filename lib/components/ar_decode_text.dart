import 'dart:math' as math;

import 'package:arsenal/colors.dart';
import 'package:flutter/material.dart';

/// Text that decodes once, left to right, from random glyphs.
///
/// The final layout is reserved from the first frame, assistive technology only ever sees [text], and under
/// reduced motion [text] is shown as is. It replays only when [text] changes.
class ArDecodeText extends StatefulWidget {
  /// Creates decoding text.
  const ArDecodeText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.duration = const Duration(milliseconds: 700),
    this.seed,
  });

  /// The final text.
  final String text;

  /// Style, merged with the ambient [DefaultTextStyle].
  final TextStyle? style;

  /// Horizontal alignment.
  final TextAlign? textAlign;

  /// Time until every glyph is resolved.
  final Duration duration;

  /// Fixes the random glyph sequence, for repeatable output.
  final int? seed;

  @override
  State<ArDecodeText> createState() => _ArDecodeTextState();
}

class _ArDecodeTextState extends State<ArDecodeText> with SingleTickerProviderStateMixin {
  // No very wide or very narrow glyphs, which would collide or leave holes.
  static const String _alphabet = 'ABCDEFGHJKLNOPQRSTUVXYZ0123456789#';
  // Glyphs change at most 20 times a second.
  static const int _stepMicroseconds = 50000;

  late final AnimationController _controller;
  late math.Random _random;
  List<String> _glyphs = const [];
  int _step = -1;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addListener(_tick)
      ..addStatusListener((status) {
        if (status.isCompleted) setState(() {});
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_started) {
      _start();
    }
    _started = true;
  }

  @override
  void didUpdateWidget(ArDecodeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text && !MediaQuery.disableAnimationsOf(context)) _start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    _random = math.Random(widget.seed);
    _step = 0;
    _shuffle();
    _controller.duration = widget.duration;
    _controller.forward(from: 0);
  }

  void _shuffle() {
    _glyphs = [for (final _ in widget.text.characters) _alphabet[_random.nextInt(_alphabet.length)]];
  }

  void _tick() {
    final step = (_controller.lastElapsedDuration?.inMicroseconds ?? 0) ~/ _stepMicroseconds;
    if (!_controller.isAnimating || step == _step) return;
    setState(() {
      _step = step;
      _shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final running = _controller.isAnimating;
    var style = DefaultTextStyle.of(context).style.merge(widget.style);
    if (MediaQuery.boldTextOf(context)) style = style.copyWith(fontWeight: FontWeight.bold);
    final textAlign = widget.textAlign ?? DefaultTextStyle.of(context).textAlign ?? TextAlign.start;

    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: CustomPaint(
        foregroundPainter: running
            ? _DecodePainter(
                text: widget.text,
                glyphs: _glyphs,
                resolved: (_controller.value * _glyphs.length).floor(),
                style: style,
                textAlign: textAlign,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )
            : null,
        // Always laid out, so nothing around it moves while decoding.
        child: Opacity(
          opacity: running ? 0 : 1,
          child: Text(widget.text, style: widget.style, textAlign: widget.textAlign),
        ),
      ),
    );
  }
}

// Draws each unresolved glyph where its final grapheme will be, so wrapping never changes.
class _DecodePainter extends CustomPainter {
  const _DecodePainter({
    required this.text,
    required this.glyphs,
    required this.resolved,
    required this.style,
    required this.textAlign,
    required this.textDirection,
    required this.textScaler,
  });

  final String text;
  final List<String> glyphs;
  final int resolved;
  final TextStyle style;
  final TextAlign textAlign;
  final TextDirection textDirection;
  final TextScaler textScaler;

  TextPainter _layout(String value, {double width = double.infinity, TextStyle? as}) {
    return TextPainter(
      text: TextSpan(text: value, style: as ?? style),
      textAlign: textAlign,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(minWidth: width.isFinite ? width : 0, maxWidth: width);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final target = _layout(text, width: size.width);
    final done = Path();
    var offset = 0;
    var index = 0;
    for (final grapheme in text.characters) {
      final selection = TextSelection(baseOffset: offset, extentOffset: offset + grapheme.length);
      final boxes = target.getBoxesForSelection(selection);
      offset += grapheme.length;
      if (index < resolved || grapheme.trim().isEmpty) {
        for (final box in boxes) {
          done.addRect(box.toRect());
        }
      } else if (boxes.isNotEmpty) {
        final glyph = _layout(glyphs[index], as: style.copyWith(color: ArsenalColors.muted));
        final slot = boxes.first.toRect();
        // Squeezed to its slot, so it never runs into a neighbour.
        final squeeze = glyph.width > slot.width * 1.1 ? slot.width * 1.1 / glyph.width : 1.0;
        canvas
          ..save()
          ..translate(slot.center.dx, slot.center.dy)
          ..scale(squeeze, 1);
        glyph.paint(canvas, Offset(-glyph.width / 2, -glyph.height / 2));
        canvas.restore();
        glyph.dispose();
      }
      index++;
    }
    canvas
      ..save()
      ..clipPath(done);
    target.paint(canvas, Offset.zero);
    canvas.restore();
    target.dispose();
  }

  @override
  bool shouldRepaint(_DecodePainter old) =>
      old.glyphs != glyphs ||
      old.resolved != resolved ||
      old.text != text ||
      old.style != style ||
      old.textAlign != textAlign ||
      old.textScaler != textScaler;
}
