import 'dart:ui' as ui;

import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _key = ValueKey('ribbon');

/// No Material here: the package has to work without it.
Widget app(Widget child, {bool still = false}) => Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Center(child: RepaintBoundary(key: _key, child: child)),
      ),
    );

Future<List<int>> pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_key));
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List().toList();
  }))!;
}

/// The number of pixels that are close to white.
int white(List<int> pixels) {
  var count = 0;
  for (var i = 0; i < pixels.length; i += 4) {
    if (pixels[i] > 170 && pixels[i + 1] > 170 && pixels[i + 2] > 170) count++;
  }
  return count;
}

Path circle(Size size) => Path()
  ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: 80));

void main() {
  final ribbons = <String, Widget Function(List<String> texts, double speed)>{
    'WaveRibbon': (texts, speed) => WaveRibbon(texts: texts, speed: speed),
    'TwistRibbon': (texts, speed) => TwistRibbon(
          texts: texts,
          speed: speed,
          twistSpeed: 0,
          shine: 0,
        ),
    'PathText': (texts, speed) => PathText(
          texts: texts,
          speed: speed,
          textColor: const Color(0xFFFFFFFF),
          ribbonColor: const Color(0xFF3B0BFF),
        ),
    'PathText on a circle': (texts, speed) => PathText(
          texts: texts,
          speed: speed,
          path: circle,
          textColor: const Color(0xFFFFFFFF),
          ribbonColor: const Color(0xFF3B0BFF),
        ),
  };

  for (final MapEntry(key: name, value: build) in ribbons.entries) {
    group(name, () {
      testWidgets('draws its text and moves it', (tester) async {
        await tester.pumpWidget(app(build(const ['HELLO'], 60)));
        await tester.pump(const Duration(milliseconds: 16));
        final before = await pixels(tester);
        await tester.pump(const Duration(milliseconds: 100));
        expect(await pixels(tester), isNot(before));
        final withText = white(before);

        await tester.pumpWidget(app(build(const [], 60)));
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
        expect(withText, greaterThan(white(await pixels(tester)) + 100));
      });

      testWidgets('stays still with reduced motion', (tester) async {
        await tester.pumpWidget(app(build(const ['HELLO'], 60), still: true));
        final before = await pixels(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(await pixels(tester), before);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('is read out once', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(app(build(const ['HELLO', 'YOU'], 60)));
        expect(find.bySemanticsLabel('HELLO, YOU'), findsOneWidget);
        semantics.dispose();
      });

      testWidgets('takes odd texts, speeds and sizes', (tester) async {
        for (final (texts, speed) in [
          (const ['SALE \u{1F389} e\u0301'], -90.0),
          (const ['', ''], 0.0),
          (['LONG ' * 200], 500.0),
        ]) {
          await tester.pumpWidget(app(build(texts, speed)));
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(
          app(SizedBox.shrink(child: build(const ['A'], 60))),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('a narrow wave has fewer bends', (tester) async {
    Future<List<int>> wave(double width, double waves) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: width,
            child: WaveRibbon(texts: const ['A'], waves: waves),
          ),
          still: true,
        ),
      );
      return pixels(tester);
    }

    expect(await wave(300, 3), await wave(300, 2));
    expect(await wave(800, 1.5), isNot(await wave(800, 1)));
  });

  testWidgets('new options are used while it runs', (tester) async {
    await tester.pumpWidget(app(const TwistRibbon(texts: ['A']), still: true));
    final before = await pixels(tester);
    await tester.pumpWidget(
      app(const TwistRibbon(texts: ['A'], twists: 3), still: true),
    );
    expect(await pixels(tester), isNot(before));

    await tester.pumpWidget(app(const WaveRibbon(texts: ['A']), still: true));
    final wave = await pixels(tester);
    await tester.pumpWidget(
      app(const WaveRibbon(texts: ['A'], amplitude: 0), still: true),
    );
    expect(await pixels(tester), isNot(wave));
  });

  group('TwistRibbon', () {
    Future<List<int>> after(WidgetTester tester, Widget ribbon) async {
      await tester.pumpWidget(app(ribbon));
      await tester.pump(const Duration(milliseconds: 16));
      return pixels(tester);
    }

    testWidgets('every option changes the drawing', (tester) async {
      const plain = TwistRibbon(texts: ['HELLO'], paused: true);
      final before = await after(tester, plain);
      for (final (name, ribbon) in const [
        (
          'line',
          TwistRibbon(texts: ['HELLO'], paused: true, shape: RibbonShape.line)
        ),
        (
          'arc',
          TwistRibbon(texts: ['HELLO'], paused: true, shape: RibbonShape.arc)
        ),
        (
          'spiral',
          TwistRibbon(texts: ['HELLO'], paused: true, shape: RibbonShape.spiral)
        ),
        ('ribbons', TwistRibbon(texts: ['HELLO'], paused: true, ribbons: 3)),
        (
          'showRibbon',
          TwistRibbon(texts: ['HELLO'], paused: true, showRibbon: false)
        ),
        ('waves', TwistRibbon(texts: ['HELLO'], paused: true, waves: 2)),
        ('depth', TwistRibbon(texts: ['HELLO'], paused: true, depth: 150)),
        ('tilt', TwistRibbon(texts: ['HELLO'], paused: true, tilt: -10)),
        (
          'perspective',
          TwistRibbon(texts: ['HELLO'], paused: true, perspective: 0)
        ),
        (
          'wide',
          TwistRibbon(
              texts: ['HELLO'], paused: true, perspective: 120, depth: 900)
        ),
        ('shading', TwistRibbon(texts: ['HELLO'], paused: true, shading: 0)),
        ('shine', TwistRibbon(texts: ['HELLO'], paused: true, shine: 1)),
        ('quality', TwistRibbon(texts: ['HELLO'], paused: true, quality: 0.25)),
      ]) {
        expect(await after(tester, ribbon), isNot(before), reason: name);
        expect(tester.takeException(), isNull, reason: name);
      }
      expect(await after(tester, plain), before);
      const two = [
        TwistRibbon(texts: ['HELLO'], paused: true, ribbons: 2, gap: 40),
        TwistRibbon(texts: ['HELLO'], paused: true, ribbons: 2, gap: 120),
      ];
      expect(await after(tester, two[0]), isNot(await after(tester, two[1])));
    });

    testWidgets('a tap and the time make an extra turn', (tester) async {
      for (final (ribbon, tap) in const [
        (
          TwistRibbon(
            texts: ['A'],
            speed: 0,
            twistSpeed: 0,
            flow: 0,
            twistOnTap: true,
          ),
          true
        ),
        (
          TwistRibbon(
            texts: ['A'],
            speed: 0,
            twistSpeed: 0,
            flow: 0,
            autoTwist: Duration(milliseconds: 200),
          ),
          false
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        final before = await after(tester, ribbon);
        if (tap) await tester.tap(find.byType(TwistRibbon));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        expect(await pixels(tester), isNot(before));
      }
    });

    testWidgets('the intro ends with the whole ribbon', (tester) async {
      Widget ribbon(bool intro) => TwistRibbon(
            texts: const ['A'],
            speed: 0,
            twistSpeed: 0,
            flow: 0,
            intro: intro,
          );
      final whole = await after(tester, ribbon(false));
      await tester.pumpWidget(const SizedBox());
      expect(await after(tester, ribbon(true)), isNot(whole));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(await pixels(tester), whole);
    });

    testWidgets('can be dragged, also when paused', (tester) async {
      final before = await after(
        tester,
        const TwistRibbon(texts: ['HELLO'], draggable: true, paused: true),
      );
      await tester.drag(find.byType(TwistRibbon), const Offset(60, 0));
      await tester.pump();
      expect(await pixels(tester), isNot(before));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('stops under the mouse with hoverSpeed 0', (tester) async {
      const ribbon = TwistRibbon(
        texts: ['HELLO'],
        speed: 60,
        twistSpeed: 0,
        flow: 0,
        hoverSpeed: 0,
      );
      await after(tester, ribbon);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(TwistRibbon)));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final before = await pixels(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(await pixels(tester), before);
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(await pixels(tester), isNot(before));
      await mouse.removePointer();
    });
  });
}
