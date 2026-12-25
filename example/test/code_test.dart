import 'package:curved_ribbon_banner_example/playground.dart';
import 'package:flutter_test/flutter_test.dart';

// On the web 140.0 is also an int. Run this file there as well:
// flutter test --platform chrome test/code_test.dart
void main() {
  test('numbers, colors and texts are written as Dart code', () {
    final values = Values({}, {
      'whole': 140.0,
      'fraction': 1.2,
      'black': 0xFF000000,
      'text': 'AA',
      'flag': true,
    });
    expect(values.arg('size', 'whole'), 'size: 140,');
    expect(values.arg('size', 'whole', 140.0), isNull);
    expect(values.code('fraction'), '1.2');
    expect(values.code('black'), 'Color(0xFF000000)');
    expect(values.code('text'), "'AA'");
    expect(values.code('flag'), 'true');
  });
}
