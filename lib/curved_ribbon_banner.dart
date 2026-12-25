/// Ribbons with moving text, and text that moves along a path.
///
/// * [CurvedRibbonBanner]: a wavy ribbon with a gradient and a passing shine.
/// * [WaveRibbon]: a flat ribbon in an even wave.
/// * [TwistRibbon]: a satin ribbon that twists in space.
/// * [PathText]: text along a loop or your own path.
///
/// ```dart
/// import 'package:curved_ribbon_banner/curved_ribbon_banner.dart';
///
/// const WaveRibbon(texts: ['FLUTTER', 'RIBBON'])
/// ```
library;

import 'src/curved_ribbon_banner.dart';
import 'src/path_text.dart';
import 'src/twist_ribbon.dart';
import 'src/wave_ribbon.dart';

export 'src/curved_ribbon_banner.dart';
export 'src/path_text.dart';
export 'src/ribbon_text.dart' show RibbonSeparator;
export 'src/twist_ribbon.dart';
export 'src/wave_ribbon.dart';
