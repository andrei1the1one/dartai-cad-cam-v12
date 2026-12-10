import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/postprocessor_qualification.dart';

void main() {
  const machine = MachinePostBinding(
    machineId: 'haas_ds30y_2024', controllerId: 'haas_ngc',
    controllerVersion: 'NGC-2024', technology: 'turning',
    axes: {'X', 'Z', 'Y', 'C'}, options: {'live_tooling'},
  );
  PostQualificationEvidence evidence({String? fingerprint, bool approved = true}) =>
      PostQualificationEvidence(
        sourceUrl: 'https://example.invalid/oem-reference', licenseId: 'user-supplied',
        postVersion: '1.0.0', fixtureSetId: 'haas-turning-fixtures-v1',
        fixtureTestsPassed: true, exactMachineFingerprint: fingerprint ?? machine.fingerprint,
        machineSampleReviewed: true, simulationReviewed: true,
        technologistApproval: approved,
      );

  test('post integrat dar neverificat permite preview, nu eliberare NC', () {
    final result = PostprocessorQualification.evaluate(
      level: PostQualificationLevel.sourceDerivedUnverified,
      machine: machine, evidence: evidence(),
    );
    expect(result.canGeneratePreview, isTrue);
    expect(result.canReleaseNc, isFalse);
  });

  test('mașina sau opțiunile diferite blochează eliberarea', () {
    final result = PostprocessorQualification.evaluate(
      level: PostQualificationLevel.machineVerified,
      machine: machine, evidence: evidence(fingerprint: 'wrong-machine'),
    );
    expect(result.canReleaseNc, isFalse);
    expect(result.blockers, isNotEmpty);
  });

  test('toate dovezile și aprobarea exactă sunt necesare', () {
    final result = PostprocessorQualification.evaluate(
      level: PostQualificationLevel.machineVerified,
      machine: machine, evidence: evidence(),
    );
    expect(result.canGeneratePreview, isTrue);
    expect(result.canReleaseNc, isTrue);
  });

  test('catalog-only nu permite nici măcar preview NC', () {
    final result = PostprocessorQualification.evaluate(
      level: PostQualificationLevel.catalogOnly,
      machine: machine, evidence: evidence(),
    );
    expect(result.canGeneratePreview, isFalse);
    expect(result.canReleaseNc, isFalse);
  });
}
