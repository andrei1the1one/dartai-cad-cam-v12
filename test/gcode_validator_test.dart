import 'package:dartai_cad_cam/services/gcode_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final validator = GcodeValidator();

  test('acceptă sintaxa de bază a unui program Haas simplu', () {
    final result = validator.validate('''
%
O1234 (TEST)
G50 S2500
G96 S180 M03
G00 X50. Z2.
G01 Z0. F0.2
M05
M30
%
''');
    expect(result.errors, 0);
    expect(result.warnings, 0);
  });

  test('detectează două moduri de mișcare în același bloc', () {
    final result = validator.validate('O1000\nG00 G01 X10.\nM30');
    expect(result.issues.any((i) => i.code == 'MOTION_CONFLICT'), isTrue);
  });

  test('detectează G96 fără limită G50', () {
    final result = validator.validate('O1000\nG96 S200 M03\nM30');
    expect(result.issues.any((i) => i.code == 'CSS_LIMIT'), isTrue);
  });

  test('detectează parametrii lipsă la G76', () {
    final result = validator.validate('O1000\nG76 X20. Z-10. K1.\nM30');
    expect(result.issues.where((i) => i.code.startsWith('G76_MISSING_')).length,
        2);
  });

  test('detectează valori F negative și M03 cu M04 simultan', () {
    final result = validator.validate('O1000\nG01 X10. F-0.2 M03 M04\nM30');
    expect(result.issues.any((i) => i.code == 'FEED_VALUE'), isTrue);
    expect(result.issues.any((i) => i.code == 'SPINDLE_DIRECTION'), isTrue);
  });

  test('raportează lipsa terminării programului', () {
    final result = validator.validate('O1000\nG00 X10.');
    expect(result.issues.any((i) => i.code == 'NO_M30'), isTrue);
  });
}
