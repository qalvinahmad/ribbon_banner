import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';
import 'package:material_ui/material_ui.dart';

import 'playground.dart';

/// The options of each widget. The initial values look good in the preview;
/// [_defaults] has the ones of the package, which the code leaves out.
const _controls = <String, List<Control>>{
  'WaveRibbon': [
    TextControl('texts', 'Texts', 'FLUTTER, RIBBON'),
    ColorControl('ribbonColor', 'Ribbon', 0xFF3B0BFF),
    ColorControl('textColor', 'Text color', 0xFFFFFFFF),
    SliderControl('height', 'Height', 260, min: 80, max: 340, unit: 'px'),
    SliderControl(
      'ribbonWidth',
      'Ribbon width',
      64,
      min: 16,
      max: 140,
      unit: 'px',
    ),
    SliderControl('fontSize', 'Font size', 30, min: 8, max: 72, unit: 'px'),
    SliderControl(
      'fontWeight',
      'Font weight',
      800,
      min: 100,
      max: 900,
      step: 100,
    ),
    SliderControl(
      'letterSpacing',
      'Letter spacing',
      0,
      min: -2,
      max: 12,
      step: 0.5,
      unit: 'px',
    ),
    ChoiceControl('separator', 'Separator', 'star', ['star', 'dot', 'none']),
    SliderControl('waves', 'Waves', 1.75, min: 0.25, max: 5, step: 0.25),
    SliderControl('amplitude', 'Wave height', 1, min: 0, max: 1, step: 0.05),
    SliderControl('speed', 'Speed', 60, min: -200, max: 200, step: 5),
    SliderControl('hoverSpeed', 'Hover speed', 1, min: 0, max: 1, step: 0.05),
    ToggleControl('draggable', 'Draggable', false),
    ToggleControl('paused', 'Paused', false),
  ],

  'TwistRibbon': [
    ChoiceControl('preset', 'Preset', 'Satin', [
      'Satin',
      'Matte',
      'Stack',
      'Spiral',
      'Text only',
    ]),
    TextControl('texts', 'Text', 'MAKE SPACE FOR IDEAS'),
    ChoiceControl('separator', 'Separator', 'dot', ['star', 'dot', 'none']),
    ColorControl('ribbonColor', 'Ribbon', 0xFF3B0BFF),
    ColorControl('textColor', 'Text color', 0xFFFFFFFF),
    ChoiceControl('shape', 'Path', 'wave', ['wave', 'line', 'arc', 'spiral']),
    ChoiceControl('fontFamily', 'Font', 'Inherit', ['Inherit', 'GeistMono']),
    ChoiceControl('direction', 'Direction', 'left', ['left', 'right']),
    SliderControl('ribbons', 'Ribbons', 1, min: 1, max: 6),
    SliderControl('gap', 'Gap', 90, min: 0, max: 200, step: 5, unit: 'px'),
    SliderControl('height', 'Height', 300, min: 80, max: 340, unit: 'px'),
    SliderControl(
      'ribbonWidth',
      'Ribbon width',
      84,
      min: 16,
      max: 160,
      unit: 'px',
    ),
    SliderControl('fontSize', 'Font size', 36, min: 8, max: 72, unit: 'px'),
    SliderControl(
      'fontWeight',
      'Font weight',
      800,
      min: 100,
      max: 900,
      step: 100,
    ),
    SliderControl(
      'letterSpacing',
      'Letter spacing',
      1,
      min: -2,
      max: 12,
      step: 0.5,
      unit: 'px',
    ),
    SliderControl('amplitude', 'Amplitude', 0.7, min: 0, max: 1, step: 0.05),
    SliderControl('waves', 'Frequency', 1.25, min: 0.25, max: 4, step: 0.05),
    SliderControl('depth', 'Depth', 60, min: 0, max: 300, step: 5, unit: 'px'),
    SliderControl('twists', 'Twists', 2, min: 0, max: 5, step: 0.25),
    SliderControl('twistSpeed', 'Twist speed', 0.4, min: -2, max: 2, step: 0.1),
    SliderControl('speed', 'Speed', 40, min: 0, max: 300, step: 5),
    SliderControl('flow', 'Flow', 0.3, min: 0, max: 2, step: 0.05),
    SliderControl('tilt', 'Tilt', 0, min: -45, max: 45, unit: '°'),
    SliderControl(
      'perspective',
      'Perspective',
      44,
      min: 0,
      max: 100,
      unit: '°',
    ),
    SliderControl('shading', 'Shading', 0.6, min: 0, max: 1, step: 0.05),
    SliderControl('shine', 'Sheen', 0.5, min: 0, max: 1, step: 0.05),
    SliderControl('hoverSpeed', 'Hover speed', 0.3, min: 0, max: 1, step: 0.05),
    SliderControl('autoTwist', 'Auto twist', 6, min: 0, max: 20, unit: 's'),
    SliderControl('quality', 'Quality', 1, min: 0.25, max: 1, step: 0.05),
    ToggleControl('showRibbon', 'Band', true),
    ToggleControl('draggable', 'Draggable', true),
    ToggleControl('twistOnTap', 'Click twist', true),
    ToggleControl('intro', 'Intro', true),
    ToggleControl('paused', 'Paused', false),
  ],

  'PathText': [
    TextControl(
      'texts',
      'Text',
      'Words can wander off, turn a full circle and still find their way.',
    ),
    ColorControl('textColor', 'Text color', 0xFF8E8E93),
    ToggleControl('ribbon', 'Ribbon', false),
    ColorControl('ribbonColor', 'Ribbon color', 0xFF3B0BFF),
    SliderControl(
      'ribbonWidth',
      'Ribbon width',
      40,
      min: 8,
      max: 80,
      unit: 'px',
    ),
    SliderControl('height', 'Height', 320, min: 160, max: 340, unit: 'px'),
    SliderControl('fontSize', 'Font size', 16, min: 8, max: 40, unit: 'px'),
    SliderControl(
      'fontWeight',
      'Font weight',
      400,
      min: 100,
      max: 900,
      step: 100,
    ),
    SliderControl(
      'letterSpacing',
      'Letter spacing',
      0,
      min: -2,
      max: 12,
      step: 0.5,
      unit: 'px',
    ),
    ChoiceControl('separator', 'Separator', 'none', ['star', 'dot', 'none']),
    SliderControl('speed', 'Speed', 40, min: -200, max: 200, step: 5),
    SliderControl('hoverSpeed', 'Hover speed', 1, min: 0, max: 1, step: 0.05),
    ToggleControl('draggable', 'Draggable', false),
    ToggleControl('paused', 'Paused', false),
  ],

  'CurvedRibbonBanner': [
    TextControl('text', 'Text', 'FLASH SALE 50% OFF'),
    ColorControl('ribbonColor', 'Ribbon', 0xFFE53935),
    ColorControl('textColor', 'Text color', 0xFFFFEB3B),
    SliderControl('height', 'Height', 96, min: 40, max: 180, unit: 'px'),
    SliderControl('fontSize', 'Font size', 18, min: 8, max: 40, unit: 'px'),
    SliderControl(
      'letterSpacing',
      'Letter spacing',
      1.2,
      min: 0,
      max: 8,
      step: 0.2,
      unit: 'px',
    ),
    SliderControl('seconds', 'Duration', 12, min: 1, max: 30, unit: 's'),
    SliderControl(
      'waveAmplitude',
      'Wave height',
      1,
      min: 0,
      max: 2,
      step: 0.05,
    ),
    SliderControl(
      'waveFrequency',
      'Bend position',
      1,
      min: 0.5,
      max: 1.5,
      step: 0.05,
    ),
  ],
};

/// What a preset of [TwistRibbon] changes. The presets are only for this page:
/// the code shows the options that they set.
const _presets = <String, Map<String, Object>>{
  'Matte': {'shine': 0.0, 'shading': 0.35, 'ribbonColor': 0xFFE4572E},
  'Stack': {
    'ribbons': 3.0,
    'ribbonWidth': 48.0,
    'fontSize': 22.0,
    'gap': 66.0,
    'amplitude': 0.3,
    'tilt': -4.0,
  },
  'Spiral': {
    'shape': 'spiral',
    'waves': 2.0,
    'twists': 1.0,
    'depth': 180.0,
    'ribbonWidth': 64.0,
    'fontSize': 28.0,
    'ribbonColor': 0xFF0F766E,
  },
  'Text only': {
    'showRibbon': false,
    'fontSize': 52.0,
    'twists': 0.0,
    'twistSpeed': 0.0,
  },
};

const _defaults = <String, Map<String, Object>>{
  'WaveRibbon': {
    'ribbonColor': 0xFF3B0BFF,
    'textColor': 0xFFFFFFFF,
    'height': 220.0,
    'ribbonWidth': 64.0,
    'fontSize': 30.0,
    'letterSpacing': 0.0,
    'separator': 'star',
    'waves': 1.75,
    'amplitude': 1.0,
    'speed': 60.0,
    'fontWeight': 800.0,
    'hoverSpeed': 1.0,
    'draggable': false,
    'paused': false,
  },
  'TwistRibbon': {
    'ribbonColor': 0xFF3B0BFF,
    'textColor': 0xFFFFFFFF,
    'height': 260.0,
    'ribbonWidth': 84.0,
    'fontSize': 36.0,
    'letterSpacing': 1.0,
    'separator': 'dot',
    'twists': 2.0,
    'amplitude': 0.7,
    'shine': 0.5,
    'speed': 40.0,
    'twistSpeed': 0.4,
    'fontWeight': 800.0,
    'hoverSpeed': 1.0,
    'draggable': false,
    'paused': false,
    'shape': 'wave',
    'fontFamily': 'Inherit',
    'ribbons': 1.0,
    'gap': 90.0,
    'waves': 1.25,
    'depth': 60.0,
    'flow': 0.3,
    'tilt': 0.0,
    'perspective': 44.0,
    'shading': 0.6,
    'autoTwist': 0.0,
    'quality': 1.0,
    'showRibbon': true,
    'twistOnTap': false,
    'intro': false,
  },
  'PathText': {
    'textColor': 0xFF8E8E93,
    'ribbonWidth': 40.0,
    'height': 320.0,
    'fontSize': 16.0,
    'letterSpacing': 0.0,
    'separator': 'none',
    'speed': 40.0,
    'fontWeight': 400.0,
    'hoverSpeed': 1.0,
    'draggable': false,
    'paused': false,
  },
  'CurvedRibbonBanner': {
    'textColor': 0xFFFFFFFF,
    'height': 64.0,
    'fontSize': 13.0,
    'letterSpacing': 1.2,
    'waveAmplitude': 1.0,
    'waveFrequency': 1.0,
    'seconds': 12.0,
  },
};

/// Pick a widget of the package, change it and copy the code for it.
class RibbonPlayground extends StatelessWidget {
  const RibbonPlayground({super.key});

  @override
  Widget build(BuildContext context) {
    return Playground(
      title: 'curved_ribbon_banner',
      command: 'flutter pub add curved_ribbon_banner material_ui',
      previewHeight: 360,
      controls: (selected) {
        final style = selected('style') ?? 'WaveRibbon';
        return [
          ChoiceControl('style', 'Widget', 'WaveRibbon', [..._controls.keys]),
          for (final control in _controls[style]!)
            _named(style, selected('TwistRibbon.preset'), control),
        ];
      },
      preview: (context, values, set) => _ribbon(values),
      code: ribbonCode,
      app: (code) =>
          """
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

/// Each widget and each preset keeps its own values. The text stays the same
/// for all presets.
String _id(String style, String? preset, String name) =>
    style != 'TwistRibbon' || name == 'preset' || name == 'texts'
    ? '$style.$name'
    : '$style.${preset ?? 'Satin'}.$name';

Control _named(String style, String? preset, Control control) {
  final id = _id(style, preset, control.id);
  final changes = style == 'TwistRibbon' ? _presets[preset] : null;
  final initial = changes?[control.id] ?? control.initial;
  return switch (control) {
    SliderControl() => SliderControl(
      id,
      control.label,
      initial as double,
      min: control.min,
      max: control.max,
      step: control.step,
      unit: control.unit,
    ),
    ToggleControl() => ToggleControl(id, control.label, initial as bool),
    ColorControl() => ColorControl(id, control.label, initial as int),
    TextControl() => TextControl(id, control.label, initial as String),
    ChoiceControl() => ChoiceControl(
      id,
      control.label,
      initial as String,
      control.options,
    ),
  };
}

/// Only [WaveRibbon] splits its text, so that sentences can have commas.
List<String> _texts(Values values) {
  final style = values.text('style');
  final text = values.text('$style.texts');
  if (style != 'WaveRibbon') return [text];
  return [
    for (final part in text.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  ];
}

Widget _ribbon(Values values) {
  final style = values.text('style');
  final preset = style == 'TwistRibbon'
      ? values.text('TwistRibbon.preset')
      : null;
  String id(String name) => _id(style, preset, name);
  double number(String name) => values.number(id(name));
  bool flag(String name) => values.flag(id(name));
  Color color(String name) => values.color(id(name));
  RibbonSeparator separator() =>
      RibbonSeparator.values.byName(values.text(id('separator')));
  FontWeight weight() =>
      FontWeight.values[number('fontWeight').round() ~/ 100 - 1];

  return switch (style) {
    'WaveRibbon' => WaveRibbon(
      texts: _texts(values),
      ribbonColor: color('ribbonColor'),
      textColor: color('textColor'),
      height: number('height'),
      ribbonWidth: number('ribbonWidth'),
      fontSize: number('fontSize'),
      letterSpacing: number('letterSpacing'),
      separator: separator(),
      waves: number('waves'),
      amplitude: number('amplitude'),
      speed: number('speed'),
      fontWeight: weight(),
      hoverSpeed: number('hoverSpeed'),
      draggable: flag('draggable'),
      paused: flag('paused'),
    ),
    'TwistRibbon' => TwistRibbon(
      // Start again to show the intro.
      key: ValueKey((preset, flag('intro'))),
      texts: _texts(values),
      ribbonColor: color('ribbonColor'),
      textColor: color('textColor'),
      height: number('height'),
      ribbonWidth: number('ribbonWidth'),
      fontSize: number('fontSize'),
      fontFamily: switch (values.text(id('fontFamily'))) {
        'Inherit' => null,
        final font => font,
      },
      letterSpacing: number('letterSpacing'),
      separator: separator(),
      shape: RibbonShape.values.byName(values.text(id('shape'))),
      ribbons: values.whole(id('ribbons')),
      gap: number('gap'),
      showRibbon: flag('showRibbon'),
      twists: number('twists'),
      amplitude: number('amplitude'),
      waves: number('waves'),
      depth: number('depth'),
      tilt: number('tilt'),
      perspective: number('perspective'),
      shading: number('shading'),
      shine: number('shine'),
      speed: _speed(values, id),
      twistSpeed: number('twistSpeed'),
      flow: number('flow'),
      autoTwist: values.whole(id('autoTwist')) == 0
          ? null
          : Duration(seconds: values.whole(id('autoTwist'))),
      twistOnTap: flag('twistOnTap'),
      intro: flag('intro'),
      quality: number('quality'),
      fontWeight: weight(),
      hoverSpeed: number('hoverSpeed'),
      draggable: flag('draggable'),
      paused: flag('paused'),
    ),
    'PathText' => PathText(
      texts: _texts(values),
      textColor: color('textColor'),
      ribbonColor: values.flag('$style.ribbon') ? color('ribbonColor') : null,
      ribbonWidth: number('ribbonWidth'),
      height: number('height'),
      fontSize: number('fontSize'),
      letterSpacing: number('letterSpacing'),
      separator: separator(),
      speed: number('speed'),
      fontWeight: weight(),
      hoverSpeed: number('hoverSpeed'),
      draggable: flag('draggable'),
      paused: flag('paused'),
    ),
    _ => CurvedRibbonBanner(
      text: values.text('$style.text'),
      ribbonColor: color('ribbonColor'),
      textColor: color('textColor'),
      height: number('height'),
      fontSize: number('fontSize'),
      letterSpacing: number('letterSpacing'),
      animationDuration: Duration(seconds: values.whole('$style.seconds')),
      waveAmplitude: number('waveAmplitude'),
      waveFrequency: number('waveFrequency'),
    ),
  };
}

/// The panel has a direction and a speed; the widget has one number for both.
double _speed(Values values, String Function(String name) id) =>
    values.number(id('speed')) *
    (values.text(id('direction')) == 'left' ? -1 : 1);

String ribbonCode(Values values) {
  final style = values.text('style');
  final preset = style == 'TwistRibbon'
      ? values.text('TwistRibbon.preset')
      : null;
  final defaults = _defaults[style]!;
  String id(String name) => _id(style, preset, name);

  return callCode('const $style', [
    for (final control in _controls[style]!)
      if (control.id == 'texts')
        'texts: [${_texts(values).map(stringCode).join(', ')}],'
      else if (control.id == 'speed' && style == 'TwistRibbon')
        _speed(values, id) == defaults['speed']
            ? null
            : 'speed: ${numberCode(_speed(values, id))},'
      else if (values.get<Object>(id(control.id)) != defaults[control.id])
        switch (control.id) {
          'preset' || 'direction' || 'ribbon' => null,
          'ribbonColor' || 'ribbonWidth'
              when style == 'PathText' && !values.flag('$style.ribbon') =>
            null,
          'separator' =>
            'separator: RibbonSeparator.${values.text(id('separator'))},',
          'shape' => 'shape: RibbonShape.${values.text(id('shape'))},',
          'fontWeight' =>
            'fontWeight: FontWeight.w${values.whole(id('fontWeight'))},',
          'seconds' =>
            'animationDuration: '
                'Duration(seconds: ${values.whole(id('seconds'))}),',
          'autoTwist' =>
            'autoTwist: Duration(seconds: ${values.whole(id('autoTwist'))}),',
          final name => values.arg(name, id(name)),
        },
  ]);
}
