import 'package:dartai_cad_cam/services/frozen_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hash-ul conținutului nu depinde de momentul salvării', () {
    final a = FrozenSpec.freeze(
      partName: 'Arbore',
      material: 'C45',
      machineId: 'victor_vturn_a26y',
      controller: 'Fanuc 0i-TF',
      operations: ['rough', 'finish'],
      axes: {'X', 'Z'},
      dimensions: {'diameter': 30, 'length': 80},
      timestamp: DateTime.utc(2026, 1, 1),
    );
    final b = FrozenSpec.freeze(
      partName: 'Arbore',
      material: 'C45',
      machineId: 'victor_vturn_a26y',
      controller: 'Fanuc 0i-TF',
      operations: ['finish', 'rough'],
      axes: {'Z', 'X'},
      dimensions: {'length': 80, 'diameter': 30},
      timestamp: DateTime.utc(2026, 1, 2),
    );
    expect(a.sha256, b.sha256);
    expect(a.verifyIntegrity(), isTrue);
  });

  test('hash-ul detectează schimbarea cotei', () {
    final spec = FrozenSpec.freeze(
      partName: 'Bucșă',
      material: 'C45',
      machineId: 'haas_ds30y',
      controller: 'Haas NGC',
      operations: ['bore'],
      axes: {'X', 'Z'},
      dimensions: {'bore': 20},
    );
    expect(spec.verifyIntegrity(), isTrue);
    final altered = FrozenSpec(
      partName: spec.partName,
      material: spec.material,
      machineId: spec.machineId,
      controller: spec.controller,
      operations: spec.operations,
      axes: spec.axes,
      dimensions: {'bore': 20.1},
      sha256: spec.sha256,
      frozenAtIso: spec.frozenAtIso,
    );
    expect(altered.verifyIntegrity(), isFalse);
  });
}
