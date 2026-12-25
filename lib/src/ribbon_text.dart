import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// What is drawn between the texts on a ribbon.
enum RibbonSeparator {
  /// A star with four points.
  star,

  /// A small round dot.
  dot,

  /// Only a space.
  none,
}

/// The texts of a ribbon, laid out once and drawn on every frame.
class RibbonText {
  RibbonText({
    required this.texts,
    required this.separator,
    required this.style,
  }) {
    final fontSize = style.fontSize!;
    for (final text in texts) {
      final whole = _layout(text);
      var index = 0;
      // Whole characters, so emoji and accents stay intact. The position comes
      // from the whole text, which keeps the kerning.
      for (final character in text.characters) {
        final start =
            whole.getOffsetForCaret(TextPosition(offset: index), Rect.zero).dx;
        final painter = _layout(character);
        _parts.add(_Part(length + start, painter.width, painter));
        index += character.length;
      }
      length += whole.width;
      whole.dispose();

      final mark = switch (separator) {
        RibbonSeparator.star => fontSize * 0.8,
        RibbonSeparator.dot => fontSize * 0.2,
        RibbonSeparator.none => 0.0,
      };
      final gap = fontSize * 0.3;
      if (mark > 0) _parts.add(_Part(length + gap, mark, null));
      length += gap * 2 + mark;
    }
  }

  final List<String> texts;
  final RibbonSeparator separator;
  final TextStyle style;
  final _parts = <_Part>[];

  /// The length of all texts and separators together.
  double length = 0;

  TextPainter _layout(String text) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  bool matches(
    List<String> texts,
    RibbonSeparator separator,
    TextStyle style,
  ) =>
      separator == this.separator &&
      style == this.style &&
      texts.length == this.texts.length &&
      texts.indexed.every((entry) => entry.$2 == this.texts[entry.$1]);

  /// Draws everything on a straight line, centered on [y].
  void paintLine(Canvas canvas, double y) {
    for (final part in _parts) {
      canvas.save();
      canvas.translate(part.center, y);
      _paintPart(canvas, part);
      canvas.restore();
    }
  }

  /// Repeats the texts along [metric], moved forward by [travel].
  void paintAlong(Canvas canvas, ui.PathMetric metric, double travel) {
    if (length <= 0 || metric.length <= 0) return;
    // On a closed path the last repeat has to meet the first one.
    final repeats = metric.isClosed
        ? (metric.length / length).round().clamp(1, 1 << 20)
        : (metric.length / length).ceil() + 1;
    final stretch = metric.isClosed ? metric.length / (repeats * length) : 1.0;
    final first = metric.isClosed ? 0.0 : travel % length - length;

    for (var repeat = 0; repeat <= repeats; repeat++) {
      if (metric.isClosed && repeat == repeats) break;
      for (final part in _parts) {
        var center = first + (repeat * length + part.center) * stretch;
        if (metric.isClosed) {
          center = (center + travel) % metric.length;
        } else if (center < 0 || center > metric.length) {
          continue;
        }
        final tangent = metric.getTangentForOffset(center);
        if (tangent == null) continue;
        canvas.save();
        canvas.translate(tangent.position.dx, tangent.position.dy);
        // Tangent.angle counts the other way round than Canvas.rotate.
        canvas.rotate(-tangent.angle);
        _paintPart(canvas, part);
        canvas.restore();
      }
    }
  }

  void _paintPart(Canvas canvas, _Part part) {
    final fontSize = style.fontSize!;
    if (part.painter case final painter?) {
      // Center the capitals instead of the line, which has room below them.
      final baseline =
          painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      painter.paint(
        canvas,
        Offset(-painter.width / 2, fontSize * 0.36 - baseline),
      );
      return;
    }
    final paint = Paint()..color = style.color!;
    final radius = part.width / 2;
    if (separator == RibbonSeparator.dot) {
      canvas.drawCircle(Offset.zero, radius, paint);
      return;
    }
    final inner = radius * 0.22;
    canvas.drawPath(
      Path()
        ..moveTo(0, -radius)
        ..quadraticBezierTo(inner, -inner, radius, 0)
        ..quadraticBezierTo(inner, inner, 0, radius)
        ..quadraticBezierTo(-inner, inner, -radius, 0)
        ..quadraticBezierTo(-inner, -inner, 0, -radius)
        ..close(),
      paint,
    );
  }

  void dispose() {
    for (final part in _parts) {
      part.painter?.dispose();
    }
  }
}

class _Part {
  const _Part(this.start, this.width, this.painter);

  final double start;
  final double width;

  /// The character, or null for a separator.
  final TextPainter? painter;

  double get center => start + width / 2;
}

/// Moves a ribbon. Changing a speed goes on from the current position.
class RibbonClock extends ChangeNotifier {
  RibbonClock(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// How far the text moves per second.
  double speed = 0;

  /// The part of [speed] that is left while a pointer is on the ribbon.
  double hoverSpeed = 1;

  /// How fast the ribbon turns and how fast its wave moves.
  double twistSpeed = 0;
  double flow = 0;

  /// The time between two extra turns.
  Duration? autoTwist;

  bool hovered = false;
  bool dragged = false;

  double travel = 0;
  double twist = 0;
  double wave = 0;

  /// How far the ribbon has come in, from 0 to 1.
  double intro = 1;

  double _hover = 1;
  double _momentum = 0;
  double _turnsLeft = 0;
  double _sinceTwist = 0;

  bool get running => _ticker.isActive;

  set running(bool value) {
    if (value == _ticker.isActive) return;
    if (value) {
      _last = Duration.zero;
      _ticker.start();
    } else {
      _ticker.stop();
      intro = 1;
    }
  }

  /// Makes one extra turn.
  void turn() {
    if (running) _turnsLeft += 2 * pi;
  }

  /// Moves the text by hand.
  void drag(double distance) {
    travel += distance;
    notifyListeners();
  }

  /// Lets go of the text, which goes on for a moment.
  void release(double velocity) {
    dragged = false;
    _momentum = running ? velocity : 0;
  }

  void _tick(Duration elapsed) {
    // Do not jump ahead after the widget was hidden for a while.
    final seconds =
        ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1).toDouble();
    _last = elapsed;

    _hover += ((hovered ? hoverSpeed : 1) - _hover) * (1 - exp(-6 * seconds));
    if (!dragged) travel += (speed * _hover + _momentum) * seconds;
    _momentum *= exp(-4 * seconds);
    if (_momentum.abs() < 1) _momentum = 0;

    if (autoTwist case final every? when every > Duration.zero) {
      _sinceTwist += seconds;
      if (_sinceTwist * 1e6 >= every.inMicroseconds) {
        _sinceTwist = 0;
        turn();
      }
    }
    final turned =
        _turnsLeft < 0.002 ? _turnsLeft : _turnsLeft * (1 - exp(-3 * seconds));
    _turnsLeft -= turned;
    twist += twistSpeed * seconds + turned;
    wave += flow * seconds;
    final moving = speed != 0 ||
        _momentum != 0 ||
        twistSpeed != 0 ||
        flow != 0 ||
        turned != 0 ||
        intro < 1;
    intro = min(1, intro + seconds / 1.4);
    if (moving) notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// The style of the letters on a ribbon.
TextStyle ribbonTextStyle(
  BuildContext context, {
  required Color color,
  required double fontSize,
  required FontWeight fontWeight,
  required double letterSpacing,
  required String? fontFamily,
}) {
  final surrounding = DefaultTextStyle.of(context).style;
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    fontFamily: fontFamily ?? surrounding.fontFamily,
    fontFamilyFallback: surrounding.fontFamilyFallback,
  );
}

/// Sizes a ribbon, clips it, reads its texts out once and passes on pointers.
class RibbonFrame extends StatelessWidget {
  const RibbonFrame({
    super.key,
    required this.texts,
    required this.height,
    required this.clock,
    required this.draggable,
    this.twistOnTap = false,
    required this.painter,
  });

  final List<String> texts;
  final double height;
  final RibbonClock clock;
  final bool draggable;
  final bool twistOnTap;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    Widget ribbon = SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRect(
        child: RepaintBoundary(child: CustomPaint(painter: painter)),
      ),
    );
    if (draggable || twistOnTap) {
      ribbon = GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Decoration: there is nothing to do here for a screen reader.
        excludeFromSemantics: true,
        onTap: twistOnTap ? clock.turn : null,
        onHorizontalDragStart: draggable ? (_) => clock.dragged = true : null,
        onHorizontalDragUpdate:
            draggable ? (details) => clock.drag(details.delta.dx) : null,
        onHorizontalDragEnd: draggable
            ? (details) => clock.release(details.velocity.pixelsPerSecond.dx)
            : null,
        onHorizontalDragCancel: draggable ? () => clock.release(0) : null,
        child: ribbon,
      );
    }
    if (clock.hoverSpeed != 1 || draggable) {
      ribbon = MouseRegion(
        cursor: draggable ? SystemMouseCursors.grab : MouseCursor.defer,
        opaque: false,
        onEnter: (_) => clock.hovered = true,
        onExit: (_) => clock.hovered = false,
        child: ribbon,
      );
    }
    return Semantics(label: texts.join(', '), child: ribbon);
  }
}
