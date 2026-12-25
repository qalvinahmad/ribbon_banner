import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';

void main() {
  group('CurvedRibbonBanner', () {
    testWidgets('renders with required parameters', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CurvedRibbonBanner(
              text: 'TEST',
              ribbonColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(CurvedRibbonBanner), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('renders with all parameters', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CurvedRibbonBanner(
              text: 'CUSTOM',
              ribbonColor: Colors.red,
              textColor: Colors.yellow,
              height: 100,
              fontSize: 20,
              letterSpacing: 2.0,
              animationDuration: Duration(seconds: 6),
              waveAmplitude: 1.5,
              waveFrequency: 0.8,
            ),
          ),
        ),
      );

      expect(find.byType(CurvedRibbonBanner), findsOneWidget);
    });

    testWidgets('has correct height', (tester) async {
      const testHeight = 80.0;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CurvedRibbonBanner(
              text: 'HEIGHT TEST',
              ribbonColor: Colors.green,
              height: testHeight,
            ),
          ),
        ),
      );

      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(CustomPaint),
          matching: find.byType(SizedBox),
        ),
      );
      expect(sizedBox.height, testHeight);
    });

    testWidgets('animates over time', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CurvedRibbonBanner(
              text: 'ANIM',
              ribbonColor: Colors.purple,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(CurvedRibbonBanner), findsOneWidget);
    });

    Widget app(Widget banner, {bool still = false}) => MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: Scaffold(body: Center(child: banner)),
          ),
        );

    Animation<double> animation(WidgetTester tester) => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(CurvedRibbonBanner),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => (paint.painter as dynamic).animation)
        .single as Animation<double>;

    testWidgets('uses a new animationDuration right away', (tester) async {
      Widget banner(int seconds) => app(CurvedRibbonBanner(
            text: 'SPEED',
            ribbonColor: Colors.red,
            animationDuration: Duration(seconds: seconds),
          ));
      await tester.pumpWidget(banner(100));
      await tester.pumpWidget(banner(10));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(animation(tester).value, closeTo(0.5, 0.02));
    });

    testWidgets('stands still when animations are disabled', (tester) async {
      await tester.pumpWidget(app(
        const CurvedRibbonBanner(text: 'STILL', ribbonColor: Colors.red),
        still: true,
      ));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('announces the text', (tester) async {
      await tester.pumpWidget(app(
        const CurvedRibbonBanner(text: 'SALE', ribbonColor: Colors.red),
      ));
      expect(find.bySemanticsLabel('SALE'), findsOneWidget);
    });

    testWidgets('paints emoji, empty text and zero size', (tester) async {
      for (final banner in const [
        CurvedRibbonBanner(text: 'SALE \u{1F389}', ribbonColor: Colors.red),
        CurvedRibbonBanner(text: '', ribbonColor: Colors.red),
        CurvedRibbonBanner(text: 'X', ribbonColor: Colors.red, height: 0),
      ]) {
        await tester.pumpWidget(app(banner));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      }
    });
  });
}
