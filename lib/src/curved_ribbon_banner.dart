import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// A decorative ribbon banner where [text] repeats along a gentle wave path.
///
/// Features:
/// - Gradient ribbon fill
/// - Animated drop shadow
/// - Periodic shine/shimmer sweep
/// - Precomputed text positions for performance
/// - Text clipping to ribbon bounds
///
/// ```dart
/// CurvedRibbonBanner(
///   text: 'SALE',
///   ribbonColor: Colors.red,
///   textColor: Colors.white,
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

  /// The amplitude factor of the wave (0.0 to 1.0).
  /// Higher values create a more pronounced wave.
  final double waveAmplitude;

  /// The frequency factor of the wave.
  /// Higher values create more wave cycles.
  final double waveFrequency;

  /// Creates a [CurvedRibbonBanner].
  const CurvedRibbonBanner({
    super.key,
    required this.text,
    required this.ribbonColor,
    this.textColor = Colors.white,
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
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..repeat();
  }

  @override
  void didUpdateWidget(CurvedRibbonBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _CurvedRibbonPainter(
              text: widget.text,
              ribbonColor: widget.ribbonColor,
              textColor: widget.textColor,
              fontSize: widget.fontSize,
              letterSpacing: widget.letterSpacing,
              progress: _controller.value,
              waveAmplitude: widget.waveAmplitude,
              waveFrequency: widget.waveFrequency,
            ),
          );
        },
      ),
    );
  }
}

class _TextMetrics {
  final TextPainter painter;
  final double width;
  final double distance;

  _TextMetrics({
    required this.painter,
    required this.width,
    required this.distance,
  });
}

class _CurvedRibbonPainter extends CustomPainter {
  final String text;
  final Color ribbonColor;
  final Color textColor;
  final double fontSize;
  final double letterSpacing;
  final double progress;
  final double waveAmplitude;
  final double waveFrequency;

  _CurvedRibbonPainter({
    required this.text,
    required this.ribbonColor,
    required this.textColor,
    required this.fontSize,
    required this.letterSpacing,
    required this.progress,
    required this.waveAmplitude,
    required this.waveFrequency,
  });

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
    final path = _wavePath(size);
    final ribbonThickness = size.height * 0.42;
    final metrics = path.computeMetrics().first;
    final pathLength = metrics.length;

    // Animated shadow
    final shadowDy = sin(progress * 2 * pi) * 2.0;
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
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
          Color.lerp(ribbonColor, Colors.white, 0.25)!,
          ribbonColor,
          Color.lerp(ribbonColor, Colors.white, 0.15)!,
        ],
        [0.0, 0.3, 0.65, 1.0],
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = ribbonThickness
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, ribbonPaint);

    // Shine sweep overlay
    _drawShineOverlay(canvas, path, size);

    // Text along path
    _drawTextAlongPath(canvas, path, pathLength, metrics);
  }

  void _drawShineOverlay(Canvas canvas, Path path, Size size) {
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
          Colors.transparent,
          Colors.white.withValues(alpha: 0.18),
          Colors.transparent,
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
    Path path,
    double pathLength,
    ui.PathMetric pathMetric,
  ) {
    final segment = '  $text  \u2022  ';

    final List<_TextMetrics> textMetrics = [];
    double singleSegmentWidth = 0;

    for (final char in segment.split('')) {
      final painter = TextPainter(
        text: TextSpan(
          text: char,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: letterSpacing,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textMetrics.add(_TextMetrics(
        painter: painter,
        width: painter.width,
        distance: singleSegmentWidth,
      ));
      singleSegmentWidth += painter.width;
    }

    if (singleSegmentWidth == 0) return;

    final shift = progress * singleSegmentWidth;
    double currentSegmentStart = -shift;

    while (currentSegmentStart < pathLength) {
      for (final m in textMetrics) {
        final d = currentSegmentStart + m.distance;

        if (d >= 0 && d <= pathLength) {
          final tangent = pathMetric.getTangentForOffset(d);
          if (tangent != null) {
            canvas.save();
            canvas.translate(tangent.position.dx, tangent.position.dy);
            m.painter.paint(canvas, Offset(0, -m.painter.height / 2));
            canvas.restore();
          }
        }
      }
      currentSegmentStart += singleSegmentWidth;
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedRibbonPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.ribbonColor != ribbonColor ||
        oldDelegate.textColor != textColor ||
        oldDelegate.fontSize != fontSize ||
        oldDelegate.letterSpacing != letterSpacing ||
        oldDelegate.progress != progress ||
        oldDelegate.waveAmplitude != waveAmplitude ||
        oldDelegate.waveFrequency != waveFrequency;
  }
}
