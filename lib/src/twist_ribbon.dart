import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ribbon_text.dart';

/// The line that a [TwistRibbon] follows.
enum RibbonShape {
  /// Up and down in waves.
  wave,

  /// Straight on.
  line,

  /// One bow, highest in the middle.
  arc,

  /// Round and round, to the viewer and back.
  spiral,
}

/// A satin ribbon that twists in space, with text printed on its front.
///
/// ```dart
/// const TwistRibbon(texts: ['MADE WITH FLUTTER'])
/// ```
class TwistRibbon extends StatefulWidget {
  /// The texts, repeated along the ribbon.
  final List<String> texts;

  /// The color of the ribbon. The back is darker.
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

  /// The line that the ribbon follows.
  final RibbonShape shape;

  /// The number of ribbons, one below the other.
  final int ribbons;

  /// The distance between the middle of two ribbons.
  final double gap;

  /// Whether the ribbon is drawn. Without it only the text is left.
  final bool showRibbon;

  /// The number of full turns across the widget. With `0` the whole
  /// ribbon turns at once; set [twistSpeed] to `0` too to keep it flat.
  final double twists;

  /// How far the ribbon bends: `0` is straight, `1` uses the whole [height].
  final double amplitude;

  /// The number of waves across the widget.
  final double waves;

  /// How far the ribbon moves to the viewer and back.
  final double depth;

  /// How far everything is rotated, in degrees. Positive is clockwise.
  final double tilt;

  /// The viewing angle in degrees, from `0` to `120`. A wide angle makes near
  /// parts larger; `0` shows everything at its own size.
  final double perspective;

  /// How dark the parts are that turn away from the light, from `0` to `1`.
  final double shading;

  /// How strongly the satin reflects light, from `0` to `1`.
  final double shine;

  /// How far the text moves per second. Negative values move it backwards.
  final double speed;

  /// How fast the ribbon turns, in radians per second.
  final double twistSpeed;

  /// How fast the wave moves. `0` keeps its shape.
  final double flow;

  /// The time between two extra turns. Never when null.
  final Duration? autoTwist;

  /// Whether a tap makes an extra turn.
  final bool twistOnTap;

  /// Whether the ribbon comes in from the left when it first appears.
  final bool intro;

  /// The detail of the ribbon and its text, from `0.25` to `1`. Lower values
  /// need less work on slow devices.
  final double quality;

  /// The part of [speed] that is left while a mouse is on the ribbon: `0`
  /// stops the text, `1` changes nothing.
  final double hoverSpeed;

  /// Whether the text can be dragged sideways.
  final bool draggable;

  /// Stops all movement.
  final bool paused;

  /// Creates a [TwistRibbon].
  const TwistRibbon({
    super.key,
    required this.texts,
    this.ribbonColor = const Color(0xFF3B0BFF),
    this.textColor = const Color(0xFFFFFFFF),
    this.height = 260,
    this.ribbonWidth = 84,
    this.fontSize = 36,
    this.fontFamily,
    this.fontWeight = FontWeight.w800,
    this.letterSpacing = 1,
    this.separator = RibbonSeparator.dot,
    this.shape = RibbonShape.wave,
    this.ribbons = 1,
    this.gap = 90,
    this.showRibbon = true,
    this.twists = 2,
    this.amplitude = 0.7,
    this.waves = 1.25,
    this.depth = 60,
    this.tilt = 0,
    this.perspective = 44,
    this.shading = 0.6,
    this.shine = 0.5,
    this.speed = 40,
    this.hoverSpeed = 1,
    this.twistSpeed = 0.4,
    this.flow = 0.3,
    this.autoTwist,
    this.twistOnTap = false,
    this.draggable = false,
    this.intro = false,
    this.paused = false,
    this.quality = 1,
  })  : assert(ribbons >= 1),
        assert(perspective >= 0 && perspective <= 120),
        assert(shading >= 0 && shading <= 1),
        assert(shine >= 0 && shine <= 1),
        assert(quality >= 0.25 && quality <= 1);

  @override
  State<TwistRibbon> createState() => _TwistRibbonState();
}

class _TwistRibbonState extends State<TwistRibbon>
    with SingleTickerProviderStateMixin {
  late final _clock = RibbonClock(this);
  RibbonText? _text;
  _Print? _print;

  @override
  void initState() {
    super.initState();
    if (widget.intro) _clock.intro = 0;
  }

  void _update() {
    final still = widget.paused ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (still) _clock.intro = 1;
    _clock
      ..speed = widget.speed
      ..hoverSpeed = widget.hoverSpeed
      ..twistSpeed = widget.twistSpeed
      ..flow = widget.flow
      ..autoTwist = widget.autoTwist
      ..running = !still;
    final style = ribbonTextStyle(
      context,
      color: widget.textColor,
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      letterSpacing: widget.letterSpacing,
      fontFamily: widget.fontFamily,
    );
    final ratio =
        (MediaQuery.maybeDevicePixelRatioOf(context) ?? 1) * widget.quality;
    final sameText =
        _text?.matches(widget.texts, widget.separator, style) ?? false;
    if (sameText &&
        _print?.width == widget.ribbonWidth &&
        _print?.ratio == ratio) {
      return;
    }
    if (!sameText) {
      _text?.dispose();
      _text = RibbonText(
        texts: List.of(widget.texts),
        separator: widget.separator,
        style: style,
      );
    }
    _print?.dispose();
    _print = _Print(_text!, widget.ribbonWidth, ratio);
  }

  @override
  void dispose() {
    _clock.dispose();
    _text?.dispose();
    _print?.dispose();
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
      twistOnTap: widget.twistOnTap,
      painter: _TwistPainter(widget: widget, print: _print!, clock: _clock),
    );
  }
}

/// One repeat of the texts as an image, to put on the bent ribbon.
class _Print {
  _Print(RibbonText text, this.width, this.ratio) : length = text.length {
    if (length <= 0 || width <= 0) return;
    // Long texts get a smaller image: graphics chips have a size limit.
    final scale = min(ratio, 4096 / max(length, width));
    final pixelWidth = max(1, (length * scale).round());
    final pixelHeight = max(1, (width * scale).round());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(pixelWidth / length, pixelHeight / width);
    text.paintLine(canvas, width / 2);
    final picture = recorder.endRecording();
    _image = picture.toImageSync(pixelWidth, pixelHeight);
    picture.dispose();
    shader = ui.ImageShader(
      _image!,
      TileMode.repeated,
      TileMode.clamp,
      Matrix4.diagonal3Values(length / pixelWidth, width / pixelHeight, 1)
          .storage,
      filterQuality: FilterQuality.medium,
    );
  }

  final double width;
  final double ratio;
  final double length;
  ui.Image? _image;
  ui.ImageShader? shader;

  void dispose() {
    shader?.dispose();
    _image?.dispose();
  }
}

typedef _Point = (double x, double y, double z);

_Point _unit(_Point p) {
  final length = sqrt(p.$1 * p.$1 + p.$2 * p.$2 + p.$3 * p.$3);
  return (p.$1 / length, p.$2 / length, p.$3 / length);
}

double _dot(_Point a, _Point b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

int _byte(double value) => (value * 255).round().clamp(0, 255);

class _TwistPainter extends CustomPainter {
  _TwistPainter({
    required this.widget,
    required this.print,
    required this.clock,
  }) : super(repaint: clock);

  final TwistRibbon widget;
  final _Print print;
  final RibbonClock clock;

  /// Rows of points across the ribbon. More rows bend the letters smoother.
  static const _rows = 5;
  static final _light = _unit((-0.35, -0.5, 0.8));

  /// Off to the side, so that the shine is a narrow band where a side turns.
  static final _shine = _unit((-0.1, -0.6, 0.8));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || widget.ribbonWidth <= 0) return;
    if (widget.tilt == 0) {
      _paintRibbons(canvas, size);
      return;
    }
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(widget.tilt * pi / 180);
    canvas.translate(-size.width / 2, -size.height / 2);
    _paintRibbons(canvas, size);
    canvas.restore();
  }

  void _paintRibbons(Canvas canvas, Size size) {
    for (var index = 0; index < widget.ribbons; index++) {
      _paintRibbon(canvas, size, index);
    }
  }

  void _paintRibbon(Canvas canvas, Size size, int index) {
    final half = widget.ribbonWidth / 2;
    final columns =
        (size.width / 5 * widget.quality).round().clamp(40, 300) + 1;
    final span = (widget.ribbons - 1) * widget.gap;
    final offset = index * widget.gap - span / 2;
    final room = max(0.0, (size.height - span) / 2 - half) * widget.amplitude;
    final distance = widget.perspective == 0
        ? double.infinity
        : size.width / 2 / tan(widget.perspective * pi / 360);
    // Every ribbon has its own twist, so that they do not look like copies.
    final twist = clock.twist + index * 0.9;
    final wave = clock.wave + index * 0.5;
    // A tilted ribbon has to be longer to reach the sides.
    final reach = 0.1 + widget.tilt.abs() / 180;

    // The middle line, starting and ending outside.
    _Point middle(double u) => (
          (u * (1 + 2 * reach) - reach) * size.width,
          switch (widget.shape) {
            RibbonShape.wave ||
            RibbonShape.spiral =>
              room * sin(2 * pi * u * widget.waves + wave + 2.6),
            RibbonShape.line => 0.0,
            RibbonShape.arc => room * (1 - 2 * sin(pi * u.clamp(0, 1))),
          },
          widget.depth *
              switch (widget.shape) {
                RibbonShape.spiral =>
                  cos(2 * pi * u * widget.waves + wave + 2.6),
                RibbonShape.line => 0.0,
                _ => sin(2 * pi * u * widget.waves * 0.7 + wave * 0.65),
              },
        );

    final positions = Float32List(columns * _rows * 2);
    final prints = Float32List(columns * _rows * 2);
    final ribbonColors = Int32List(columns * _rows);
    final textColors = Int32List(columns * _rows);
    final facing = Float32List(columns);
    var along = -clock.travel % max(print.length, 1.0);
    var previous = middle(0);

    for (var column = 0; column < columns; column++) {
      final u = column / (columns - 1);
      final here = middle(u);
      final next = middle(u + 0.001);
      final (tx, ty, tz) = _unit(
        (next.$1 - here.$1, next.$2 - here.$2, next.$3 - here.$3),
      );
      along += sqrt(
        pow(here.$1 - previous.$1, 2) +
            pow(here.$2 - previous.$2, 2) +
            pow(here.$3 - previous.$3, 2),
      );
      previous = here;

      // Two directions across the ribbon: down the screen and to the viewer.
      final flat = sqrt(tx * tx + ty * ty);
      final (nx, ny) = (-ty / flat, tx / flat);
      final (bx, by, bz) = (-tz * ny, tz * nx, tx * ny - ty * nx);
      // Slows down where a side faces the viewer, so the text stays readable.
      final turn = 2 * pi * widget.twists * (u - 0.3) + twist;
      final angle = turn - 0.45 * sin(2 * turn);
      final (c, s) = (cos(angle), sin(angle));
      final (wx, wy, wz) = (nx * c + bx * s, ny * c + by * s, bz * s);
      var normal = (bx * c - nx * s, by * c - ny * s, bz * c);
      facing[column] = normal.$3;
      final front = normal.$3 >= 0;
      if (!front) normal = (-normal.$1, -normal.$2, -normal.$3);

      final light = max(0.0, _dot(normal, _light));
      final glow = pow(max(0.0, _dot(normal, _shine)), 90) * widget.shine;
      final shade = 1 -
          widget.shading *
              (front ? 0.6 * (1 - light) : 0.33 + 0.75 * (1 - light));
      final color = Color.lerp(
        Color.lerp(const Color(0xFF000000), widget.ribbonColor, shade),
        const Color(0xFFFFFFFF),
        glow * (front ? 0.3 : 0.9),
      )!
          .withValues(alpha: widget.ribbonColor.a);
      final argb = _byte(color.a) << 24 |
          _byte(color.r) << 16 |
          _byte(color.g) << 8 |
          _byte(color.b);
      final gray = (255 * (1 - widget.shading * 0.5 * (1 - light)))
          .round()
          .clamp(0, 255);
      final textColor = 0xFF000000 | gray << 16 | gray << 8 | gray;

      for (var row = 0; row < _rows; row++) {
        final across = row / (_rows - 1) * 2 - 1;
        final i = column * _rows + row;
        final z = here.$3 + wz * across * half;
        final zoom = distance.isFinite
            ? distance / max(distance - z, distance * 0.1)
            : 1.0;
        positions[i * 2] = size.width / 2 +
            (here.$1 + wx * across * half - size.width / 2) * zoom;
        positions[i * 2 + 1] =
            size.height / 2 + (offset + here.$2 + wy * across * half) * zoom;
        prints[i * 2] = along;
        prints[i * 2 + 1] = (across + 1) * half;
        ribbonColors[i] = argb;
        textColors[i] = textColor;
      }
    }

    final all = <int>[];
    final front = <int>[];
    // The intro shows more and more of it.
    final shown = Curves.easeInOutCubic.transform(clock.intro.clamp(0, 1));
    final last = ((columns - 1) * shown).round();
    for (var column = 0; column < last; column++) {
      final readable = facing[column] + facing[column + 1] > 0;
      for (var row = 0; row < _rows - 1; row++) {
        final a = column * _rows + row;
        final quad = [a, a + 1, a + _rows, a + 1, a + _rows, a + _rows + 1];
        all.addAll(quad);
        if (readable) front.addAll(quad);
      }
    }

    // Triangles have hard edges, so soften them with a thin line below.
    if (widget.showRibbon && widget.ribbonColor.a == 1) {
      final edge = Paint()
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      Offset at(int i) => Offset(positions[i * 2], positions[i * 2 + 1]);
      for (var column = 0; column < last; column++) {
        edge.color = Color(ribbonColors[column * _rows]);
        for (final row in const [0, _rows - 1]) {
          final i = column * _rows + row;
          canvas.drawLine(at(i), at(i + _rows), edge);
        }
      }
    }

    if (all.isEmpty) return;
    if (widget.showRibbon) {
      final ribbon = ui.Vertices.raw(
        VertexMode.triangles,
        positions,
        colors: ribbonColors,
        indices: Uint16List.fromList(all),
      );
      canvas.drawVertices(ribbon, BlendMode.dst, Paint());
      ribbon.dispose();
    }

    final shader = print.shader;
    if (shader == null || front.isEmpty) return;
    final text = ui.Vertices.raw(
      VertexMode.triangles,
      positions,
      textureCoordinates: prints,
      colors: textColors,
      indices: Uint16List.fromList(front),
    );
    canvas.drawVertices(text, BlendMode.modulate, Paint()..shader = shader);
    text.dispose();
  }

  @override
  bool shouldRepaint(_TwistPainter old) =>
      old.widget != widget || old.print != print;
}
