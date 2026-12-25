import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ribbon_text.dart';

/// Text that keeps moving along a path, with or without a ribbon behind it.
///
/// Without a [path] the text comes in from the left, makes a loop and leaves
/// on the right. Give your own [path] for any other shape. On a closed path,
/// such as a circle, the text goes round without a gap.
///
/// ```dart
/// PathText(
///   texts: const ['Around and around'],
///   path: (size) => Path()
///     ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: 90)),
/// )
/// ```
class PathText extends StatefulWidget {
  /// The texts, repeated along the path.
  final List<String> texts;

  /// Builds the path for the size of the widget. Only its first line is used.
  ///
  /// Pass a function that does not change, such as a top-level one. A new
  /// closure on every build draws the same thing but costs a little more.
  final Path Function(Size size) path;

  /// The color of the text and the separators.
  final Color textColor;

  /// The color of the ribbon behind the text. No ribbon when null.
  final Color? ribbonColor;

  /// The width of the ribbon. Only used with a [ribbonColor].
  final double ribbonWidth;

  /// The height of the widget. It fills the available width.
  final double height;

  /// The size of the text.
  final double fontSize;

  /// The font. The one of the surrounding text when null.
  final String? fontFamily;

  /// The weight of the text.
  final FontWeight fontWeight;

  /// The space between letters.
  final double letterSpacing;

  /// What is drawn between the texts.
  final RibbonSeparator separator;

  /// How far the text moves per second. Negative values move it backwards.
  final double speed;

  /// The part of [speed] that is left while a mouse is on the ribbon: `0`
  /// stops the text, `1` changes nothing.
  final double hoverSpeed;

  /// Whether the text can be dragged sideways.
  final bool draggable;

  /// Stops all movement.
  final bool paused;

  /// Creates a [PathText].
  const PathText({
    super.key,
    required this.texts,
    this.path = loop,
    this.textColor = const Color(0xFF8E8E93),
    this.ribbonColor,
    this.ribbonWidth = 40,
    this.height = 320,
    this.fontSize = 16,
    this.fontFamily,
    this.fontWeight = FontWeight.w400,
    this.letterSpacing = 0,
    this.separator = RibbonSeparator.none,
    this.speed = 40,
    this.hoverSpeed = 1,
    this.draggable = false,
    this.paused = false,
  });

  /// The default path: in from the left, one loop and out on the right.
  static Path loop(Size size) {
    final width = size.width;
    final height = size.height;
    final radius = min(width * 0.13, height * 0.19);
    final center = Offset(width * 0.42, height * 0.42);
    // Leaves the circle on its left side, heading down.
    const turn = pi * 1.6;
    const end = pi / 2 - turn;
    final leave = center + Offset(cos(end), sin(end)) * radius;
    final heading = Offset(sin(end), -cos(end));
    return Path()
      ..moveTo(-30, -height * 0.05)
      ..cubicTo(
        width * 0.05,
        height * 0.5,
        center.dx - radius * 2.2,
        center.dy + radius,
        center.dx,
        center.dy + radius,
      )
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius),
        pi / 2,
        -turn,
        false,
      )
      ..cubicTo(
        leave.dx + heading.dx * radius * 1.5,
        leave.dy + heading.dy * radius * 1.5,
        width * 0.62,
        height * 0.86,
        width + 40,
        height * 0.88,
      );
  }

  @override
  State<PathText> createState() => _PathTextState();
}

class _PathTextState extends State<PathText>
    with SingleTickerProviderStateMixin {
  late final _clock = RibbonClock(this);
  RibbonText? _text;

  void _update() {
    _clock
      ..speed = widget.speed
      ..hoverSpeed = widget.hoverSpeed
      ..running = !widget.paused &&
          !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final style = ribbonTextStyle(
      context,
      color: widget.textColor,
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      letterSpacing: widget.letterSpacing,
      fontFamily: widget.fontFamily,
    );
    if (_text?.matches(widget.texts, widget.separator, style) ?? false) return;
    _text?.dispose();
    _text = RibbonText(
      texts: List.of(widget.texts),
      separator: widget.separator,
      style: style,
    );
  }

  @override
  void dispose() {
    _clock.dispose();
    _text?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _update();
    return RibbonFrame(
      texts: widget.texts,
      height: widget.height,
      clock: _clock,
      draggable: widget.draggable,
      painter: _PathTextPainter(
        text: _text!,
        clock: _clock,
        path: widget.path,
        ribbonColor: widget.ribbonColor,
        ribbonWidth: widget.ribbonWidth,
      ),
    );
  }
}

class _PathTextPainter extends CustomPainter {
  _PathTextPainter({
    required this.text,
    required this.clock,
    required this.path,
    required this.ribbonColor,
    required this.ribbonWidth,
  }) : super(repaint: clock);

  final RibbonText text;
  final RibbonClock clock;
  final Path Function(Size size) path;
  final Color? ribbonColor;
  final double ribbonWidth;

  // The path only depends on the size, so measure it once.
  Size? _size;
  late Path _path;
  ui.PathMetric? _metric;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (size != _size) {
      _size = size;
      _path = path(size);
      _metric = _path.computeMetrics().firstOrNull;
    }
    if (ribbonColor case final color?) {
      canvas.drawPath(
        _path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = ribbonWidth
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (_metric case final metric?) {
      text.paintAlong(canvas, metric, clock.travel);
    }
  }

  @override
  bool shouldRepaint(_PathTextPainter old) =>
      old.text != text ||
      old.path != path ||
      old.ribbonColor != ribbonColor ||
      old.ribbonWidth != ribbonWidth;
}
