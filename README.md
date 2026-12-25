# curved_ribbon_banner

A Flutter widget that draws a wavy ribbon with your text running along it. The
ribbon has a gradient, a soft moving shadow and a passing shine.

**[Try it in your browser](https://qalvinahmad.github.io/ribbon_banner/)**: change the options and copy the code.

![Five ribbons from the example app](https://raw.githubusercontent.com/qalvinahmad/ribbon_banner/main/screenshots/example.png)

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
            child: CurvedRibbonBanner(
              text: 'FLASH SALE 50% OFF',
              ribbonColor: Colors.red,
              textColor: Colors.yellow,
            ),
          ),
        ),
      ),
    );
```

The ribbon fills the available width.

```dart
const CurvedRibbonBanner(
  text: 'PREMIUM MEMBER',
  ribbonColor: Colors.teal,
  height: 80,
  fontSize: 18,
  animationDuration: Duration(seconds: 4),
)
```

## Options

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
- Screen readers read `text` once.
- Letters follow the wave but stay upright. Each character is drawn on its own,
  so joined scripts such as Arabic are not supported.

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
