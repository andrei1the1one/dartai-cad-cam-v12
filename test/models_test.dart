import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/models/cnc_project.dart';
import 'package:dartai_cad_cam/models/machine_profile.dart';

void main() {
  test('machine profiles contain Haas and Victor', () {
    expect(MachineProfile.supported.length, 2);
    expect(
      MachineProfile.fromId(MachineId.victorVturnA26y.name)?.hasSubSpindle,
      isFalse,
    );
  });

  test('project JSON round trip preserves data', () {
    final now = DateTime.utc(2026, 11, 8);
    final project = CncProject(
      id: 'test-1',
      name: 'Test part',
      machineId: MachineId.haasDs30y.name,
      createdAt: now,
      updatedAt: now,
      gCode: 'G21',
    );

    final restored = CncProject.fromJson(project.toJson());
    expect(restored.id, project.id);
    expect(restored.name, project.name);
    expect(restored.machineId, project.machineId);
    expect(restored.gCode, 'G21');
  });
}
