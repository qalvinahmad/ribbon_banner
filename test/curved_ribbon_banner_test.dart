import 'package:flutter/material.dart';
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
  });
}
