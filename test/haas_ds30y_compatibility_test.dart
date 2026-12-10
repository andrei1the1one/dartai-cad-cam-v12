import 'package:dartai_cad_cam/services/gcode_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final validator = GcodeValidator();

  test('acceptă forme G53 întâlnite în programele Haas DS-30Y furnizate', () {
    final result = validator.validate('''
O25462
G00 G53 X0.
G53 X0.
G53 G01 B-799.3 F600.
M30
''');
    expect(result.issues.where((i) => i.code == 'G53_NO_MOTION_MODE'), isEmpty);
    expect(result.errors, 0);
  });

  test('recunoaște ciclul G76 Haas într-un singur bloc', () {
    final result = validator.validate('''
O25465
G76 X76. Z-29.5 K1. D0.2 A60 P1 F2.0
M30
''');
    expect(result.issues.where((i) => i.code.startsWith('G76_MISSING_')), isEmpty);
    expect(result.issues.where((i) => i.code == 'G76_DEPTH'), isEmpty);
  });

  test('acceptă blocuri reprezentative pentru sculă antrenată și sincronizare', () {
    final result = validator.validate('''
O25462
G00 G54 G18 G40 G80 G97 G99
M133 P3500
G00 C0. X105.2
G00 Y0.
G243 R99.2 X73.2 Q0.4 Z-26.5 P0. F50.
G80
M135
G199 R0.
G53 G01 B-799.3 F600.
G198
M30
''');
    expect(result.errors, 0);
    expect(result.issues.where((i) => i.code == 'MOTION_CONFLICT'), isEmpty);
  });

  test('nu interpretează cuvintele din comentarii sau după punct și virgulă', () {
    final result = validator.validate('''
O1000 (M03 M04 X1 X2)
G01 X10. F0.2 ; M03 M04 X2
M30
''');
    expect(result.issues.where((i) => i.code == 'DUPLICATE_AXIS'), isEmpty);
    expect(result.issues.where((i) => i.code == 'SPINDLE_DIRECTION'), isEmpty);
    expect(result.errors, 0);
  });

  test('detectează paranteze neechilibrate', () {
    final result = validator.validate('O1000\nG01 X10. (comentariu\nM30');
    expect(result.issues.any((i) => i.code == 'PARENTHESIS'), isTrue);
  });
}
