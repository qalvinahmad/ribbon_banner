import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// A decorative ribbon banner where [text] repeats along a gentle wave path.
///
/// Features:
/// - Gradient ribbon fill
/// - Animated drop shadow
/// - Periodic shine/shimmer sweep
/// - Letters are laid out once and reused on every frame
/// - Stops moving when the platform asks for reduced motion
///
/// ```dart
/// CurvedRibbonBanner(
///   text: 'SALE',
///   ribbonColor: Color(0xFFE53935),
///   textColor: Color(0xFFFFFFFF),
/// )
/// ```
class CurvedRibbonBanner extends StatefulWidget {
  /// The text that repeats along the wave path.
  final String text;

  /// The fill color of the ribbon.
  final Color ribbonColor;

  /// The color of the repeating text.
  final Color textColor;

  /// The height of the widget.
  final double height;

  /// The font size of the repeating text.
  final double fontSize;

  /// Letter spacing between characters.
  final double letterSpacing;

  /// Duration of one full animation cycle.
  final Duration animationDuration;

  /// How far the ribbon bends. `0.0` removes the bends; values above `1.0`
  /// can draw outside [height].
  final double waveAmplitude;

  /// Moves the two bends of the wave sideways.
  ///
  /// `1.0` is a regular wave. Lower values pull the bends to the left, higher
  /// values push them to the right. The number of bends does not change.
  final double waveFrequency;

  /// Creates a [CurvedRibbonBanner].
  const CurvedRibbonBanner({
    super.key,
    required this.text,
    required this.ribbonColor,
    this.textColor = const Color(0xFFFFFFFF),
    this.height = 64,
    this.fontSize = 13,
    this.letterSpacing = 1.2,
    this.animationDuration = const Duration(seconds: 12),
    this.waveAmplitude = 1.0,
    this.waveFrequency = 1.0,
  });

  @override
  State<CurvedRibbonBanner> createState() => _CurvedRibbonBannerState();
}

class _CurvedRibbonBannerState extends State<CurvedRibbonBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_Letter> _letters;

  @override
  void initState() {
    super.initState();
    _letters = _layoutLetters();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  void _updateAnimation() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  List<_Letter> _layoutLetters() {
    final letters = <_Letter>[];
    var distance = 0.0;
    // Iterate over whole characters so emoji and accents stay intact.
    for (final character in '  ${widget.text}  \u2022  '.characters) {
      final painter = TextPainter(
        text: TextSpan(
          text: character,
          style: TextStyle(
            color: widget.textColor,
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: widget.letterSpacing,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      letters.add(_Letter(painter: painter, distance: distance));
      distance += painter.width;
    }
    return letters;
  }

  void _disposeLetters() {
    for (final letter in _letters) {
      letter.painter.dispose();
    }
  }

  @override
  void didUpdateWidget(CurvedRibbonBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationDuration != widget.animationDuration) {
      // A running repeat() keeps its old period, so start it again.
      _controller.duration = widget.animationDuration;
      if (_controller.isAnimating) _controller.repeat();
    }
    if (oldWidget.text != widget.text ||
        oldWidget.textColor != widget.textColor ||
        oldWidget.fontSize != widget.fontSize ||
        oldWidget.letterSpacing != widget.letterSpacing) {
      _disposeLetters();
      _letters = _layoutLetters();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _disposeLetters();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.text,
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: CustomPaint(
          painter: _CurvedRibbonPainter(
            letters: _letters,
            ribbonColor: widget.ribbonColor,
            animation: _controller,
            waveAmplitude: widget.waveAmplitude,
            waveFrequency: widget.waveFrequency,
          ),
        ),
      ),
    );
  }
}

class _Letter {
  final TextPainter painter;

  /// Distance from the start of the repeated text.
  final double distance;

  const _Letter({required this.painter, required this.distance});
}

class _CurvedRibbonPainter extends CustomPainter {
  final List<_Letter> letters;
  final Color ribbonColor;
  final Animation<double> animation;
  final double waveAmplitude;
  final double waveFrequency;

  _CurvedRibbonPainter({
    required this.letters,
    required this.ribbonColor,
    required this.animation,
    required this.waveAmplitude,
    required this.waveFrequency,
  }) : super(repaint: animation);

  Path _wavePath(Size size) {
    final amplitude = size.height * 0.4 * waveAmplitude;
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.25 * waveFrequency,
      size.height * 0.7 - amplitude,
      size.width * 0.5,
      size.height * 0.45,
    );
    path.quadraticBezierTo(
      size.width * 0.75 * waveFrequency,
      size.height * 0.45 + amplitude,
      size.width,
      size.height * 0.25,
    );
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final progress = animation.value;
    final path = _wavePath(size);
    final ribbonThickness = size.height * 0.42;

    // Animated shadow
    final shadowDy = sin(progress * 2 * pi) * 2.0;
    final shadowPaint = Paint()
      ..color = _black.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = ribbonThickness
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path.shift(Offset(0, 2 + shadowDy)), shadowPaint);

    // Gradient ribbon fill
    final ribbonPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(size.width, 0),
        [
          ribbonColor,
          Color.lerp(ribbonColor, _white, 0.25)!,
          ribbonColor,
          Color.lerp(ribbonColor, _white, 0.15)!,
        ],
        [0.0, 0.3, 0.65, 1.0],
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = ribbonThickness
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, ribbonPaint);

    // Shine sweep overlay
    _drawShineOverlay(canvas, path, size, progress);

    // Text along path
    _drawTextAlongPath(canvas, path.computeMetrics().first, size, progress);
  }

  void _drawShineOverlay(
    Canvas canvas,
    Path path,
    Size size,
    double progress,
  ) {
    final shineProgress = (progress * 4) % 1.0;
    if (shineProgress > 0.6) return;

    final normalizedShine = shineProgress / 0.6;
    final shineX = normalizedShine * (size.width + 60) - 30;
    const shineWidth = 30.0;

    final shinePaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(shineX - shineWidth, 0),
        Offset(shineX + shineWidth, 0),
        [
          const Color(0x00FFFFFF),
          _white.withValues(alpha: 0.18),
          const Color(0x00FFFFFF),
        ],
        [0.0, 0.5, 1.0],
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.42
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, shinePaint);
  }

  void _drawTextAlongPath(
    Canvas canvas,
    ui.PathMetric path,
    Size size,
    double progress,
  ) {
    final textWidth = letters.last.distance + letters.last.painter.width;
    if (textWidth <= 0) return;

    // Letters slide in and out at the sides instead of popping.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, -size.height, size.width, size.height * 2),
    );
    for (var start = -progress * textWidth;
        start < path.length;
        start += textWidth) {
      for (final letter in letters) {
        final offset = start + letter.distance;
        if (offset <= -letter.painter.width || offset > path.length) continue;

        final tangent = path.getTangentForOffset(offset < 0 ? 0 : offset);
        if (tangent == null) continue;
        var position = tangent.position;
        if (offset < 0) position += tangent.vector * offset;
        letter.painter.paint(
          canvas,
          position.translate(0, -letter.painter.height / 2),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CurvedRibbonPainter oldDelegate) {
    return oldDelegate.letters != letters ||
        oldDelegate.ribbonColor != ribbonColor ||
        oldDelegate.waveAmplitude != waveAmplitude ||
        oldDelegate.waveFrequency != waveFrequency;
  }
}
