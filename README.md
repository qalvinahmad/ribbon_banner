# curved_ribbon_banner

Ribbons with moving text for Flutter, and text that follows any path.

- `TwistRibbon`: a satin ribbon that twists in space
- `WaveRibbon`: a flat ribbon in an even wave
- `PathText`: text along a loop or your own path
- `CurvedRibbonBanner`: a banner with a gradient, a shadow and a passing shine

**[Try it in your browser](https://qalvinahmad.github.io/ribbon_banner/)**: change the options and copy the code.

![TwistRibbon, WaveRibbon and PathText](https://raw.githubusercontent.com/qalvinahmad/ribbon_banner/main/screenshots/ribbons.png)

The package is called `curved_ribbon_banner`; this repository is `ribbon_banner`.

## Install

```bash
flutter pub add curved_ribbon_banner
```

Needs Flutter 3.27 or newer. No other dependencies.

## Use

```dart
import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: TwistRibbon(texts: ['MAKE SPACE FOR IDEAS']),
          ),
        ),
      ),
    );
```

Every widget fills the available width.

```dart
const WaveRibbon(texts: ['FLUTTER', 'RIBBON'])
```

```dart
PathText(
  texts: const ['Around and around'],
  path: (size) => Path()
    ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: 90)),
)
```

```dart
const CurvedRibbonBanner(
  text: 'PREMIUM MEMBER',
  ribbonColor: Colors.teal,
  height: 80,
  fontSize: 18,
)
```

![CurvedRibbonBanner in five styles](https://raw.githubusercontent.com/qalvinahmad/ribbon_banner/main/screenshots/example.png)

## Options

### TwistRibbon, WaveRibbon and PathText

| Option | Type | `TwistRibbon` | `WaveRibbon` | `PathText` | Meaning |
|---|---|---|---|---|---|
| `texts` | `List<String>` | required | required | required | Texts repeated along the ribbon |
| `ribbonColor` | `Color` | violet | violet | none | Ribbon color. `PathText` has a ribbon only when you set it. |
| `textColor` | `Color` | white | white | gray | Color of text and separators |
| `height` | `double` | `260` | `220` | `320` | Height of the widget |
| `ribbonWidth` | `double` | `84` | `64` | `40` | Width of the ribbon |
| `fontSize` | `double` | `36` | `30` | `16` | Text size |
| `fontFamily` | `String?` | inherited | inherited | inherited | Font |
| `fontWeight` | `FontWeight` | `w800` | `w800` | `w400` | Text weight |
| `letterSpacing` | `double` | `1` | `0` | `0` | Space between letters |
| `separator` | `RibbonSeparator` | `dot` | `star` | `none` | What is drawn between texts |
| `speed` | `double` | `40` | `60` | `40` | Text movement per second. Negative goes to the left. |
| `hoverSpeed` | `double` | `1` | `1` | `1` | Part of `speed` that is left under a mouse. `0` stops the text. |
| `draggable` | `bool` | `false` | `false` | `false` | Lets people drag the text sideways |
| `paused` | `bool` | `false` | `false` | `false` | Stops all movement |
| `waves` | `double` | `1.25` | `1.75` | | Waves across the width. A narrow `WaveRibbon` shows fewer, so that it does not fold. |
| `amplitude` | `double` | `0.7` | `1` | | How far the ribbon bends, from `0` to `1` |
| `path` | `Path Function(Size)` | | | a loop | The path that the text follows |

### Only TwistRibbon

| Option | Type | Default | Meaning |
|---|---|---|---|
| `shape` | `RibbonShape` | `wave` | `wave`, `line`, `arc` or `spiral` |
| `ribbons` | `int` | `1` | Number of ribbons, one below the other |
| `gap` | `double` | `90` | Distance between the middle of two ribbons |
| `showRibbon` | `bool` | `true` | `false` leaves only the text |
| `twists` | `double` | `2` | Full turns across the width |
| `twistSpeed` | `double` | `0.4` | How fast the ribbon turns, in radians per second |
| `flow` | `double` | `0.3` | How fast the wave moves |
| `depth` | `double` | `60` | How far the ribbon moves to the viewer and back |
| `tilt` | `double` | `0` | Rotation in degrees |
| `perspective` | `double` | `44` | Viewing angle in degrees, `0` to `120` |
| `shading` | `double` | `0.6` | How dark the parts are that turn away, `0` to `1` |
| `shine` | `double` | `0.5` | Strength of the satin shine, `0` to `1` |
| `autoTwist` | `Duration?` | none | Time between two extra turns |
| `twistOnTap` | `bool` | `false` | A tap makes an extra turn |
| `intro` | `bool` | `false` | The ribbon comes in from the left at first |
| `quality` | `double` | `1` | Detail, `0.25` to `1`. Lower is lighter for slow devices. |

### CurvedRibbonBanner

| Option | Type | Default | Meaning |
|---|---|---|---|
| `text` | `String` | required | Text repeated along the ribbon |
| `ribbonColor` | `Color` | required | Base color of the ribbon |
| `textColor` | `Color` | white | Text color |
| `height` | `double` | `64` | Height of the widget. The ribbon is 42% of it. |
| `fontSize` | `double` | `13` | Text size |
| `letterSpacing` | `double` | `1.2` | Space between letters |
| `animationDuration` | `Duration` | 12 s | Time in which the text moves by one repeat |
| `waveAmplitude` | `double` | `1.0` | How far the ribbon bends. Above `1.0` it can draw outside `height`. |
| `waveFrequency` | `double` | `1.0` | Moves the two bends left (below 1) or right (above 1). It does not add bends. |

## Good to know

- The animation runs as long as the widget is visible. It stops when the
  platform asks for reduced motion.
- The back of a `TwistRibbon` has no text, as on a real ribbon.
- Screen readers read the text once.
- Each character is drawn on its own, so joined scripts such as Arabic are not supported.

## Example

The example app has a playground: change the options, watch the widget update and
copy the matching code.

[![The playground with a live preview, controls and code](https://raw.githubusercontent.com/qalvinahmad/ribbon_banner/main/screenshots/playground.png)](https://qalvinahmad.github.io/ribbon_banner/)

```bash
git clone https://github.com/qalvinahmad/ribbon_banner.git
cd ribbon_banner/example
flutter run -d chrome
```

## License

MIT, see [LICENSE](LICENSE).
