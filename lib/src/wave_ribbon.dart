import 'dart:math';

import 'package:flutter/widgets.dart';

import 'path_text.dart';
import 'ribbon_text.dart';

/// A flat ribbon in an even wave, with text that turns with it.
///
/// ```dart
/// const WaveRibbon(texts: ['FLUTTER', 'RIBBON'])
/// ```
class WaveRibbon extends StatefulWidget {
  /// The texts, repeated along the ribbon.
  final List<String> texts;

  /// The color of the ribbon.
  final Color ribbonColor;

  /// The color of the text and the separators.
  final Color textColor;

  /// The height of the widget. It fills the available width.
  final double height;

  /// The width of the ribbon.
  final double ribbonWidth;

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

  /// The number of waves across the widget. A narrow widget shows fewer when
  /// the ribbon would fold over itself.
  final double waves;

  /// How far the ribbon bends: `0` is straight, `1` uses the whole [height].
  final double amplitude;

  /// How far the text moves per second. Negative values move it backwards.
  final double speed;

  /// The part of [speed] that is left while a mouse is on the ribbon: `0`
  /// stops the text, `1` changes nothing.
  final double hoverSpeed;

  /// Whether the text can be dragged sideways.
  final bool draggable;

  /// Stops all movement.
  final bool paused;

  /// Creates a [WaveRibbon].
  const WaveRibbon({
    super.key,
    required this.texts,
    this.ribbonColor = const Color(0xFF3B0BFF),
    this.textColor = const Color(0xFFFFFFFF),
    this.height = 220,
    this.ribbonWidth = 64,
    this.fontSize = 30,
    this.fontFamily,
    this.fontWeight = FontWeight.w800,
    this.letterSpacing = 0,
    this.separator = RibbonSeparator.star,
    this.waves = 1.75,
    this.amplitude = 1,
    this.speed = 60,
    this.hoverSpeed = 1,
    this.draggable = false,
    this.paused = false,
  });

  @override
  State<WaveRibbon> createState() => _WaveRibbonState();
}

class _WaveRibbonState extends State<WaveRibbon> {
  late Path Function(Size) _path = _wave(widget);

  static Path Function(Size) _wave(WaveRibbon widget) => (size) {
        final room = max(0.0, (size.height - widget.ribbonWidth) / 2);
        // The sharpest bend is at the top and the bottom of a wave.
        final bend = room * widget.amplitude.abs() * widget.ribbonWidth * 0.75;
        final most =
            bend == 0 ? double.infinity : size.width / (2 * pi * sqrt(bend));
        final waves = min(widget.waves, most);
        double y(double x) =>
            size.height / 2 +
            room *
                widget.amplitude *
                sin(2 * pi * (waves * x / size.width + 0.4));
        // Starts and ends outside, so that letters never pop in.
        final outside = widget.ribbonWidth + widget.fontSize;
        final path = Path()..moveTo(-outside, y(-outside));
        for (var x = -outside + 4; x < size.width + outside; x += 4) {
          path.lineTo(x, y(x));
        }
        return path;
      };

  @override
  void didUpdateWidget(WaveRibbon old) {
    super.didUpdateWidget(old);
    if (old.waves != widget.waves ||
        old.amplitude != widget.amplitude ||
        old.ribbonWidth != widget.ribbonWidth ||
        old.fontSize != widget.fontSize) {
      _path = _wave(widget);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PathText(
      texts: widget.texts,
      path: _path,
      textColor: widget.textColor,
      ribbonColor: widget.ribbonColor,
      ribbonWidth: widget.ribbonWidth,
      height: widget.height,
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      letterSpacing: widget.letterSpacing,
      separator: widget.separator,
      speed: widget.speed,
      fontFamily: widget.fontFamily,
      hoverSpeed: widget.hoverSpeed,
      draggable: widget.draggable,
      paused: widget.paused,
    );
  }
}
