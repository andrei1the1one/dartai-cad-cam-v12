import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/cam_technology_registry_v10_8.dart';

void main() {
  test('registry exposes ten independent technology definitions', () {
    expect(CamTechnologyRegistryV108.definitions.length, 10);
    expect(CamTechnologyRegistryV108.byId(CamTechnologyV108.wireEdm).axes, containsAll({'X', 'Y', 'U', 'V'}));
    expect(CamTechnologyRegistryV108.byId(CamTechnologyV108.additiveFdm).axes, contains('E'));
  });

  test('EDM job is blocked when technology-specific parameters are absent', () {
    final result = CamPreflightV108.validate(const CamJobRequestV108(
      technology: CamTechnologyV108.wireEdm,
      pathKind: CamPathKindV108.wireContour,
      parameters: {'wire_diameter_mm': 0.25},
      machineFingerprint: 'BM400|M80|options-pending',
      materialId: 'D2',
      postprocessorId: 'bm400_m80',
    ));
    expect(result.state, CamReleaseStateV108.blocked);
    expect(result.errors.any((e) => e.contains('workpiece_thickness_mm')), isTrue);
    expect(result.canReleaseNc, isFalse);
  });

  test('no NC release without every qualification gate', () {
    final result = CamPreflightV108.validate(const CamJobRequestV108(
      technology: CamTechnologyV108.laser,
      pathKind: CamPathKindV108.sheetContour,
      parameters: {'power_w': 2000, 'kerf_mm': 0.15},
      machineFingerprint: 'laser|controller|options',
      materialId: '304L',
      postprocessorId: 'laser_post',
      postprocessorQualified: true,
      referenceTestsPassed: true,
      independentSimulationPassed: true,
      operatorApproved: false,
    ));
    expect(result.state, CamReleaseStateV108.blocked);
    expect(result.errors, contains('Aprobarea operatorului/responsabilului tehnologic lipsește.'));
  });

  test('complete qualified job can pass release gate', () {
    final result = CamPreflightV108.validate(const CamJobRequestV108(
      technology: CamTechnologyV108.plasma,
      pathKind: CamPathKindV108.sheetContour,
      parameters: {'current_a': 45, 'cut_height_mm': 1.5, 'kerf_mm': 1.8},
      machineFingerprint: 'plasma|controller|model|options',
      materialId: 'S235JR',
      postprocessorId: 'plasma_post_exact',
      postprocessorQualified: true,
      referenceTestsPassed: true,
      independentSimulationPassed: true,
      operatorApproved: true,
    ));
    expect(result.state, CamReleaseStateV108.qualified);
    expect(result.canReleaseNc, isTrue);
  });
}
