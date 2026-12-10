import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/models/turning_part.dart';
import 'package:dartai_cad_cam/services/freecad_bridge.dart';

void main() {
  const bridge = FreeCadBridge();
  const part = TurningPart(
    name: 'Test shaft',
    material: 'AISI 4140',
    stockDiameter: 30,
    totalLength: 40,
    profile: [ProfilePoint(24, 0), ProfilePoint(24, -10), ProfilePoint(25, -10), ProfilePoint(25, -35)],
  );

  test('creates FreeCAD macro with revolved profile and STEP export', () {
    final macro = bridge.buildRevolutionMacro(part, outputDirectory: '/tmp/dartai');
    expect(macro, contains('solid = face.revolve'));
    expect(macro, contains("Part.export([obj], step_path)"));
    expect(macro, contains('StockDiameter'));
  });

  test('rejects invalid geometry instead of repairing it', () {
    const invalid = TurningPart(
      name: 'Invalid', material: 'Steel', stockDiameter: 20, totalLength: 10,
      profile: [ProfilePoint(25, 0), ProfilePoint(15, -5)],
    );
    expect(() => bridge.buildRevolutionMacro(invalid, outputDirectory: '/tmp'), throwsArgumentError);
  });

  test('rejects unsafe document names only when empty after sanitization', () {
    final macro = bridge.buildRevolutionMacro(part, outputDirectory: '/tmp', documentName: 'Part 01');
    expect(macro, contains("DOC_NAME = 'Part_01'"));
  });
}
