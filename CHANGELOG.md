## 1.2.0

Three new widgets. No changes needed in your code.

- New: `TwistRibbon`, a satin ribbon that twists in space. It has four shapes,
  several ribbons at once, perspective, tilt, shading and sheen, and can react
  to a mouse, a drag or a tap.
- New: `WaveRibbon`, a flat ribbon in an even wave.
- New: `PathText`, text along a loop or your own path, with or without a ribbon.
- The playground has all widgets, with presets for `TwistRibbon`.

## 1.1.0

Works on Flutter 3.50. No changes needed in your code.

- No longer uses `package:flutter/material.dart`, which Flutter 3.47 deprecated.
  The banner works in apps with `material_ui` and in apps without it.
- A new `animationDuration` now takes effect on a running banner.
- Emoji and combined characters are no longer split into broken halves.
- Letters slide in and out at the left edge instead of popping.
- The text is laid out once instead of on every frame.
- The animation stops when the platform asks for reduced motion.
- Screen readers can read the text.
- No more error when the widget has no size.
- Corrected the documentation of `waveFrequency`, the repository links and the
  minimum versions (Flutter 3.27, Dart 3.6; older versions never compiled).
- Example: a playground with a live preview, controls and code to copy.
  It also runs online, see the README.

## 1.0.0

- Initial release.
- `CurvedRibbonBanner` widget with repeating text along a curved wave path.
- Gradient ribbon fill with animated drop shadow.
- Periodic shimmer/shine sweep effect.
- Configurable text, colors, height, font size, and wave shape.
- MIT license.
