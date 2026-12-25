import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';
import 'package:material_ui/material_ui.dart';

import 'playground.dart';

/// Change a [CurvedRibbonBanner] and copy the code for it.
class RibbonPlayground extends StatelessWidget {
  const RibbonPlayground({super.key});

  @override
  Widget build(BuildContext context) {
    return Playground(
      title: 'CurvedRibbonBanner',
      command: 'flutter pub add curved_ribbon_banner material_ui',
      controls: (_) => const [
        TextControl('text', 'Text', 'FLASH SALE 50% OFF'),
        ColorControl('ribbon', 'Ribbon', 0xFFE53935),
        ColorControl('textColor', 'Text color', 0xFFFFEB3B),
        SliderControl('height', 'Height', 96, min: 40, max: 180, unit: 'px'),
        SliderControl('fontSize', 'Font size', 18, min: 8, max: 40, unit: 'px'),
        SliderControl('spacing', 'Letter spacing', 1.2,
            min: 0, max: 8, step: 0.2, unit: 'px'),
        SliderControl('seconds', 'Duration', 12, min: 1, max: 30, unit: 's'),
        SliderControl('amplitude', 'Wave height', 1,
            min: 0, max: 2, step: 0.05),
        SliderControl('frequency', 'Bend position', 1,
            min: 0.5, max: 1.5, step: 0.05),
      ],
      preview: (context, values, set) => CurvedRibbonBanner(
        text: values.text('text'),
        ribbonColor: values.color('ribbon'),
        textColor: values.color('textColor'),
        height: values.number('height'),
        fontSize: values.number('fontSize'),
        letterSpacing: values.number('spacing'),
        animationDuration: Duration(seconds: values.whole('seconds')),
        waveAmplitude: values.number('amplitude'),
        waveFrequency: values.number('frequency'),
      ),
      code: ribbonCode,
      app: (code) => """
import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: ${indent(code.replaceAll('const ', ''), 10).trimLeft()},
        ),
      ),
    );
  }
}
""",
    );
  }
}

String ribbonCode(Values values) => callCode('const CurvedRibbonBanner', [
      'text: ${values.code('text')},',
      'ribbonColor: ${values.code('ribbon')},',
      values.arg('textColor', 'textColor', 0xFFFFFFFF),
      values.arg('height', 'height', 64.0),
      values.arg('fontSize', 'fontSize', 13.0),
      values.arg('letterSpacing', 'spacing', 1.2),
      if (values.whole('seconds') != 12)
        'animationDuration: Duration(seconds: ${values.whole('seconds')}),',
      values.arg('waveAmplitude', 'amplitude', 1.0),
      values.arg('waveFrequency', 'frequency', 1.0),
    ]);
