import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A small playground: a live preview, controls for it and the matching code.
///
/// Only used by the example app. It is not part of the package.

const _page = Color(0xFF0B0B0B);
const _panel = Color(0xFF121212);
const _fill = Color(0xFF212121);
const _line = Color(0xFF2A2A2A);
const _muted = Color(0xFFA1A1AA);
const _text = Color(0xFFFAFAFA);
const _sans = 'Geist';
const _mono = 'GeistMono';

sealed class Control {
  const Control(this.id, this.label, this.initial);

  final String id;
  final String label;
  final Object initial;
}

class SliderControl extends Control {
  const SliderControl(
    super.id,
    super.label,
    double super.initial, {
    required this.min,
    required this.max,
    this.step = 1,
    this.unit = '',
  });

  final double min;
  final double max;
  final double step;
  final String unit;
}

class ToggleControl extends Control {
  const ToggleControl(super.id, super.label, bool super.initial);
}

/// A color, stored as an opaque `0xFFRRGGBB` number.
class ColorControl extends Control {
  const ColorControl(super.id, super.label, int super.initial);
}

class TextControl extends Control {
  const TextControl(super.id, super.label, String super.initial);
}

class ChoiceControl extends Control {
  const ChoiceControl(
      super.id, super.label, String super.initial, this.options);

  final List<String> options;
}

/// The current value of every control.
class Values {
  Values(this._changed, this._defaults);

  final Map<String, Object> _changed;
  final Map<String, Object> _defaults;

  T get<T>(String id) => (_changed[id] ?? _defaults[id]) as T;
  double number(String id) => get<double>(id);
  int whole(String id) => get<double>(id).round();
  bool flag(String id) => get<bool>(id);
  String text(String id) => get<String>(id);
  Color color(String id) => Color(get<int>(id));

  /// `name: value,` or nothing when the value is [packageDefault].
  String? arg(String name, String id, [Object? packageDefault]) {
    final value = get<Object>(id);
    return value == packageDefault ? null : '$name: ${code(id)},';
  }

  String code(String id) => switch (get<Object>(id)) {
        // On the web 140.0 is also an int, so tell colors apart by their size:
        // they are opaque, which makes them larger than any slider value.
        final num color when color > 0xFFFFFF => colorCode(color.toInt()),
        final num number => numberCode(number.toDouble()),
        final String text => stringCode(text),
        final other => '$other',
      };
}

String numberCode(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');

String colorCode(int argb) =>
    'Color(0x${argb.toRadixString(16).toUpperCase().padLeft(8, '0')})';

String stringCode(String text) {
  final escaped = text
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$');
  return "'$escaped'";
}

/// Writes `name(` and one argument per line, skipping the empty ones.
String callCode(String name, List<String?> args) =>
    '$name(\n${indent(args.nonNulls.join('\n'), 2)}\n)';

String indent(String code, int spaces) => code
    .split('\n')
    .map((line) => line.isEmpty ? line : ' ' * spaces + line)
    .join('\n');

class Playground extends StatefulWidget {
  const Playground({
    super.key,
    required this.title,
    required this.command,
    required this.controls,
    required this.preview,
    required this.code,
    required this.app,
    this.previewHeight = 260,
  });

  final String title;

  /// The install command.
  final String command;

  /// The controls to show. [selected] reads the choices made so far, so that a
  /// choice can decide which other controls there are.
  final List<Control> Function(String? Function(String id) selected) controls;
  final Widget Function(
    BuildContext context,
    Values values,
    void Function(String id, Object value) set,
  ) preview;

  /// The code of the widget in the preview.
  final String Function(Values values) code;

  /// A complete `main.dart` around that code.
  final String Function(String code) app;
  final double previewHeight;

  @override
  State<Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<Playground> {
  final _changed = <String, Object>{};
  bool _dark = true;
  bool _fullApp = false;
  bool _copied = false;
  int _resets = 0;

  void _set(String id, Object value) => setState(() {
        _changed[id] = value;
        _copied = false;
      });

  @override
  Widget build(BuildContext context) {
    final controls = widget.controls((id) => _changed[id] as String?);
    final values = Values(
      _changed,
      {for (final control in controls) control.id: control.initial},
    );
    final snippet = widget.code(values);
    final code = _fullApp ? widget.app(snippet) : snippet;

    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        fontFamily: _sans,
        colorScheme: const ColorScheme.dark(primary: _text, surface: _panel),
      ),
      child: Material(
          color: _page,
          // The controls have a fixed height, so cap very large system text.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Panel(
                          title: widget.title,
                          actions: [
                            _TextButton(
                              icon: _dark ? Icons.light_mode : Icons.dark_mode,
                              label: _dark ? 'Light' : 'Dark',
                              onTap: () => setState(() => _dark = !_dark),
                            ),
                          ],
                          child: _buildPreview(values),
                        ),
                        const SizedBox(height: 16),
                        _Panel(
                          title: 'Customize',
                          actions: [
                            _TextButton(
                              icon: Icons.replay,
                              label: 'Reset',
                              onTap: () => setState(() {
                                _changed.clear();
                                _copied = false;
                                _resets++;
                              }),
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: _buildControls(controls, values),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Panel(
                          title: 'Code',
                          actions: [
                            _TextButton(
                              icon: _fullApp
                                  ? Icons.unfold_less
                                  : Icons.unfold_more,
                              label: _fullApp ? 'Widget only' : 'Full app',
                              onTap: () => setState(() {
                                _fullApp = !_fullApp;
                                _copied = false;
                              }),
                            ),
                            _TextButton(
                              icon: _copied ? Icons.check : Icons.copy,
                              label: _copied ? 'Copied' : 'Copy',
                              onTap: () async {
                                await Clipboard.setData(
                                    ClipboardData(text: code));
                                if (mounted) setState(() => _copied = true);
                              },
                            ),
                          ],
                          child: _Code(command: widget.command, code: code),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )),
    );
  }

  Widget _buildPreview(Values values) {
    return Theme(
      data: ThemeData(brightness: _dark ? Brightness.dark : Brightness.light),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: widget.previewHeight,
          color: _dark ? _page : const Color(0xFFF1F1F4),
          alignment: Alignment.center,
          child: Builder(
            builder: (context) => widget.preview(context, values, _set),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(List<Control> controls, Values values) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final columns = constraints.maxWidth >= 840
            ? 3
            : constraints.maxWidth >= 540
                ? 2
                : 1;
        final width = ((constraints.maxWidth - gap * (columns - 1)) / columns)
            .floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final control in controls)
              SizedBox(
                key: ValueKey('${control.id}/$_resets'),
                width: width,
                height: 44,
                child: _buildControl(control, values),
              ),
          ],
        );
      },
    );
  }

  Widget _buildControl(Control control, Values values) {
    void set(Object value) => _set(control.id, value);
    return switch (control) {
      SliderControl() => PlaygroundSlider(
          label: control.label,
          value: values.number(control.id),
          min: control.min,
          max: control.max,
          step: control.step,
          unit: control.unit,
          onChanged: set,
        ),
      ToggleControl() => _Toggle(
          label: control.label,
          value: values.flag(control.id),
          onChanged: set,
        ),
      ColorControl() => _ColorField(
          label: control.label,
          value: values.get<int>(control.id),
          onChanged: set,
        ),
      TextControl() => _Cell(
          label: control.label,
          child: _Input(value: values.text(control.id), onChanged: set),
        ),
      ChoiceControl() => _Cell(
          label: control.label,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: values.text(control.id),
              isDense: true,
              isExpanded: true,
              dropdownColor: _fill,
              borderRadius: BorderRadius.circular(12),
              style: const TextStyle(
                fontFamily: _sans,
                fontSize: 13,
                color: _text,
              ),
              iconEnabledColor: _muted,
              selectedItemBuilder: (context) => [
                for (final option in control.options)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(option, overflow: TextOverflow.ellipsis),
                  ),
              ],
              items: [
                for (final option in control.options)
                  DropdownMenuItem(value: option, child: Text(option)),
              ],
              onChanged: (option) => set(option!),
            ),
          ),
        ),
    };
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.actions,
    required this.child,
  });

  final String title;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 6, 8),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _text,
                      ),
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: _page,
              borderRadius: BorderRadius.circular(16),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _TextButton extends StatelessWidget {
  const _TextButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: _muted,
        textStyle: const TextStyle(fontFamily: _sans, fontSize: 13),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      icon: Icon(icon, size: 15),
      label: Text(label),
    );
  }
}

BoxDecoration _cellDecoration({bool focused = false}) => BoxDecoration(
      color: _panel,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: focused ? _muted : _panel),
    );

const _labelStyle = TextStyle(fontSize: 13, color: _muted);

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 8),
      decoration: _cellDecoration(),
      child: Row(
        children: [
          Text(label, style: _labelStyle),
          const SizedBox(width: 12),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: child),
          ),
        ],
      ),
    );
  }
}

/// A slider that fills its whole cell. Drag, tap or use the arrow keys.
class PlaygroundSlider extends StatefulWidget {
  const PlaygroundSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.unit = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final String unit;
  final ValueChanged<double> onChanged;

  @override
  State<PlaygroundSlider> createState() => _PlaygroundSliderState();
}

class _PlaygroundSliderState extends State<PlaygroundSlider> {
  static const _handle = 10.0;
  bool _focused = false;

  double _snap(double value) {
    final steps = ((value - widget.min) / widget.step).round();
    final snapped = widget.min + steps * widget.step;
    // Two decimals are enough for every step used here.
    return double.parse(
      snapped.clamp(widget.min, widget.max).toStringAsFixed(2),
    );
  }

  void _change(double value) {
    final next = _snap(value);
    if (next != widget.value) widget.onChanged(next);
  }

  String _show(double value) => '${numberCode(_snap(value))}${widget.unit}';

  @override
  Widget build(BuildContext context) {
    final up = widget.value + widget.step;
    final down = widget.value - widget.step;
    return Semantics(
      slider: true,
      label: widget.label,
      value: _show(widget.value),
      increasedValue: _show(up),
      decreasedValue: _show(down),
      onIncrease: () => _change(up),
      onDecrease: () => _change(down),
      excludeSemantics: true,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: (node, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.arrowRight) {
            _change(up);
          } else if (key == LogicalKeyboardKey.arrowLeft) {
            _change(down);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final range = constraints.maxWidth - 2 - _handle;
            void drag(double x) => _change(
                  widget.min +
                      (x - _handle / 2) / range * (widget.max - widget.min),
                );
            final share =
                (widget.value - widget.min) / (widget.max - widget.min);
            return MouseRegion(
              cursor: SystemMouseCursors.resizeLeftRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => drag(details.localPosition.dx),
                onHorizontalDragUpdate: (details) =>
                    drag(details.localPosition.dx),
                child: Container(
                  decoration: _cellDecoration(focused: _focused),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        width: _handle + range * share.clamp(0.0, 1.0),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: _fill,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Container(
                          width: 3,
                          height: 18,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7A7A7A),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        child: Row(
                          children: [
                            Text(widget.label, style: _labelStyle),
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    for (var i = 0; i < 6; i++)
                                      Container(
                                        width: 1,
                                        height: 7,
                                        color: _line,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            Text(
                              _show(widget.value),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: _text,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: Material(
          color: _panel,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onChanged(!value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: _labelStyle)),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36,
                    height: 20,
                    padding: const EdgeInsets.all(3),
                    alignment:
                        value ? Alignment.centerRight : Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: value ? const Color(0xFFCBCBD0) : _line,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value ? const Color(0xFF1D1D20) : _muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Input extends StatefulWidget {
  const _Input({
    super.key,
    required this.value,
    required this.onChanged,
    this.mono = false,
    this.maxLength,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool mono;
  final int? maxLength;

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      style: TextStyle(
        fontFamily: widget.mono ? _mono : _sans,
        fontSize: 12.5,
        color: _text,
      ),
      inputFormatters: [
        if (widget.maxLength case final max?)
          LengthLimitingTextInputFormatter(max),
      ],
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: _fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _ColorField extends StatefulWidget {
  const _ColorField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_ColorField> createState() => _ColorFieldState();
}

class _ColorFieldState extends State<_ColorField> {
  /// Changes when the picker sets the color, to refill the text field.
  int _picks = 0;

  String get _hex =>
      '#${(widget.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  void _type(String text) {
    final match = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(text.trim());
    if (match != null) {
      widget.onChanged(0xFF000000 | int.parse(match[1]!, radix: 16));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Cell(
      label: widget.label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: 'Pick ${widget.label}',
            child: InkWell(
              borderRadius: BorderRadius.circular(7),
              onTap: () => showDialog<void>(
                context: context,
                barrierColor: Colors.black38,
                builder: (context) => _ColorPicker(
                  title: widget.label,
                  value: widget.value,
                  onChanged: (color) {
                    widget.onChanged(color);
                    setState(() => _picks++);
                  },
                ),
              ),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Color(widget.value),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: const Color(0xFF3A3A3A)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: _Input(
              key: ValueKey(_picks),
              value: _hex,
              mono: true,
              maxLength: 7,
              onChanged: _type,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorPicker extends StatefulWidget {
  const _ColorPicker({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<_ColorPicker> {
  static const _presets = [
    0xFFFFFFFF, 0xFFA1A1AA, 0xFF27272A, 0xFF000000, //
    0xFFEF4444, 0xFFF97316, 0xFFEAB308, 0xFF22C55E,
    0xFF14B8A6, 0xFF0EA5E9, 0xFF6366F1, 0xFFEC4899,
  ];

  late HSVColor _color = HSVColor.fromColor(Color(widget.value));

  void _pick(HSVColor color) {
    setState(() => _color = color);
    final rgb = color.toColor();
    int part(double value) => (value * 255).round();
    widget.onChanged(
      0xFF000000 | part(rgb.r) << 16 | part(rgb.g) << 8 | part(rgb.b),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget slider(
      String label,
      double value,
      double max,
      HSVColor Function(double value) change,
    ) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SizedBox(
          height: 44,
          child: PlaygroundSlider(
            label: label,
            value: value.roundToDouble(),
            min: 0,
            max: max,
            unit: max == 100 ? '%' : '°',
            onChanged: (value) => _pick(change(value)),
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: _page,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _line),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(fontSize: 15, color: _text),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _color.toColor(),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: _line),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in _presets)
                    Semantics(
                      button: true,
                      label: colorCode(preset).substring(10, 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () => _pick(HSVColor.fromColor(Color(preset))),
                        child: Container(
                          width: 38,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Color(preset),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: _line),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              slider('Hue', _color.hue, 360, _color.withHue),
              slider(
                'Saturation',
                _color.saturation * 100,
                100,
                (value) => _color.withSaturation(value / 100),
              ),
              slider(
                'Brightness',
                _color.value * 100,
                100,
                (value) => _color.withValue(value / 100),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Code extends StatelessWidget {
  const _Code({required this.command, required this.code});

  final String command;
  final String code;

  static final _tokens = RegExp(
    r"(//.*)|('(?:\\.|[^'\\])*')|\b(import|void|class|extends|const|final|int|return|override|super|true|false|null)\b|\b(0x[0-9A-Fa-f]+|\d+(?:\.\d+)?)\b|\b([A-Z]\w*)\b",
  );
  static const _colors = [
    Color(0xFF6B6B73),
    Color(0xFFA5D6A7),
    Color(0xFFC4A7F5),
    Color(0xFFF2B880),
    Color(0xFF8AB9F1),
  ];

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in _tokens.allMatches(code)) {
      spans.add(TextSpan(text: code.substring(end, match.start)));
      final kind = Iterable<int>.generate(5)
          .firstWhere((group) => match.group(group + 1) != null);
      spans.add(
        TextSpan(text: match[0], style: TextStyle(color: _colors[kind])),
      );
      end = match.end;
    }
    spans.add(TextSpan(text: code.substring(end)));

    const style = TextStyle(
      fontFamily: _mono,
      fontSize: 12.5,
      height: 1.6,
      color: Color(0xFFD4D4D8),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: SelectableText(
            '\$ $command',
            style: style.copyWith(color: _muted),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: SelectableText.rich(TextSpan(style: style, children: spans)),
        ),
      ],
    );
  }
}
