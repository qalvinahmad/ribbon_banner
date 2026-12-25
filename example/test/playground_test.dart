import 'package:curved_ribbon_banner_example/main.dart';
import 'package:curved_ribbon_banner_example/playground.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The text of the code panel, below the install command.
String code(WidgetTester tester) => tester
    .widgetList<SelectableText>(find.byType(SelectableText))
    .last
    .textSpan!
    .toPlainText();

Future<void> open(WidgetTester tester, double width) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ExampleApp());
  await tester.pump();
}

void main() {
  // The default test font is much wider than the one the app uses.
  setUpAll(() async {
    await (FontLoader(
      'Geist',
    )..addFont(rootBundle.load('fonts/Geist-Regular.ttf'))).load();
    await (FontLoader(
      'GeistMono',
    )..addFont(rootBundle.load('fonts/GeistMono-Regular.ttf'))).load();
  });

  testWidgets('a slider changes the code and Reset undoes it', (tester) async {
    await open(tester, 1000);
    final before = code(tester);
    final slider = tester.widget<PlaygroundSlider>(
      find.widgetWithText(PlaygroundSlider, 'Height'),
    );
    slider.onChanged(slider.value + slider.step);
    await tester.pump(const Duration(milliseconds: 400));
    expect(code(tester), contains('height: 261,'));
    await tester.tap(find.text('Reset'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(code(tester), before);
  });

  testWidgets('dragging a slider to its end gives its maximum', (tester) async {
    await open(tester, 1000);
    final slider = find.widgetWithText(PlaygroundSlider, 'Height');
    await tester.dragFrom(tester.getCenter(slider), const Offset(600, 0));
    await tester.pump(const Duration(milliseconds: 400));
    final widget = tester.widget<PlaygroundSlider>(slider);
    expect(widget.value, widget.max);
  });

  testWidgets('a hex color is used once it is complete', (tester) async {
    await open(tester, 1000);
    final field = find
        .byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.controller!.text.startsWith('#'),
        )
        .first;
    final before = code(tester);
    await tester.enterText(field, '#12');
    await tester.pump(const Duration(milliseconds: 400));
    expect(code(tester), before);
    await tester.enterText(field, '#123abc');
    await tester.pump(const Duration(milliseconds: 400));
    expect(code(tester), contains('Color(0xFF123ABC)'));
  });

  testWidgets('quotes and dollar signs stay valid in the code', (tester) async {
    await open(tester, 1000);
    await tester.enterText(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is TextField && !widget.controller!.text.startsWith('#'),
          )
          .first,
      r"A'\$",
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(code(tester), contains(r"'A\'\\\$'"));
  });

  testWidgets('Copy puts the shown code on the clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await open(tester, 1000);
    await tester.tap(find.text('Full app'));
    await tester.pump();
    await tester.tap(find.text('Copy'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(copied, code(tester));
    expect(copied, contains('void main()'));
    expect(find.text('Copied'), findsOneWidget);
  });

  testWidgets('fits a narrow phone', (tester) async {
    await open(tester, 320);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Examples'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('every widget shows and has its own code', (tester) async {
    await open(tester, 1000);
    for (final name in [
      'TwistRibbon',
      'PathText',
      'CurvedRibbonBanner',
      'WaveRibbon',
    ]) {
      await tester.tap(find.byType(DropdownButton<String>).first);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(name).last);
      await tester.pump(const Duration(milliseconds: 500));
      expect(code(tester), startsWith('const $name('));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a preset fills in its options and keeps the text', (
    tester,
  ) async {
    await open(tester, 1000);
    Future<void> pick(int menu, String name) async {
      await tester.tap(find.byType(DropdownButton<String>).at(menu));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(name).last);
      await tester.pump(const Duration(milliseconds: 500));
    }

    await pick(0, 'TwistRibbon');
    expect(code(tester), contains('speed: -40,'));
    await tester.enterText(find.byType(TextField).first, 'HELLO');
    await tester.pump(const Duration(milliseconds: 500));
    for (final (preset, line) in [
      ('Stack', 'ribbons: 3,'),
      ('Spiral', 'shape: RibbonShape.spiral,'),
      ('Text only', 'showRibbon: false,'),
      ('Matte', 'shine: 0,'),
    ]) {
      await pick(1, preset);
      expect(code(tester), contains(line));
      expect(code(tester), contains("texts: ['HELLO'],"));
      expect(code(tester), isNot(contains('preset')));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('every widget fits small and medium screens', (tester) async {
    for (final width in [320.0, 700.0]) {
      await open(tester, width);
      for (final name in ['TwistRibbon', 'PathText', 'CurvedRibbonBanner']) {
        await tester.tap(find.byType(DropdownButton<String>).first);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text(name).last);
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: '$name at $width');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
