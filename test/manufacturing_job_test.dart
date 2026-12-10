import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/core/manufacturing/manufacturing_job.dart';

void main() {
  ManufacturingJob validJob() => const ManufacturingJob(
        id: 'job-001',
        name: 'Arbore test',
        units: 'mm',
        machineProfileId: 'haas_ds30y',
        material: 'AISI 4140',
        stockDescription: 'Bară rotundă Ø52 x 82 mm',
        dimensions: [
          SourcedDimension(
            id: 'd1',
            label: 'Diametru brut',
            value: 52,
            unit: 'mm',
            origin: DimensionOrigin.drawingPrinted,
            sourceRef: 'drawing:p1:callout-1',
            operatorConfirmed: true,
          ),
        ],
        tools: [
          ToolDefinition(
            id: 'T0101',
            label: 'Cuțit degroșare',
            toolType: 'turning_insert',
            diameterMm: 12,
            cornerRadiusMm: 0.8,
          ),
        ],
        operations: [
          ManufacturingOperation(
            id: 'op-1',
            order: 1,
            kind: ManufacturingOperationKind.turningProfile,
            label: 'Strunjire profil exterior',
            requiredAxes: {CncAxis.x, CncAxis.z},
            toolId: 'T0101',
            feedMmPerRev: 0.22,
            surfaceSpeedMPerMin: 180,
            depthOfCutMm: 1.5,
          ),
        ],
      );

  test('acceptă contractul minim X/Z, fără a-l certifica', () {
    final audit = ManufacturingJobValidator.validate(
      validJob(),
      machine: MachineCapabilityProfile.haasDs30y,
    );
    expect(audit.mayPostProcess, isTrue);
    expect(audit.warnings, greaterThan(0));
  });

  test('blochează cote inferate sau neconfirmate', () {
    final job = validJob();
    final changed = ManufacturingJob(
      id: job.id,
      name: job.name,
      units: job.units,
      machineProfileId: job.machineProfileId,
      material: job.material,
      stockDescription: job.stockDescription,
      dimensions: const [
        SourcedDimension(
          id: 'd1',
          label: 'Diametru brut',
          value: 52,
          unit: 'mm',
          origin: DimensionOrigin.inferred,
        ),
      ],
      tools: job.tools,
      operations: job.operations,
    );
    final audit = ManufacturingJobValidator.validate(
      changed,
      machine: MachineCapabilityProfile.haasDs30y,
    );
    expect(audit.mayPostProcess, isFalse);
    expect(audit.findings.any((f) => f.code == 'UNCONFIRMED_DIMENSION'), isTrue);
  });

  test('blochează Y chiar dacă mașina fizică are axa Y', () {
    final job = validJob();
    final operation = ManufacturingOperation(
      id: 'op-1',
      order: 1,
      kind: ManufacturingOperationKind.turningProfile,
      label: 'Operație pe Y',
      requiredAxes: {CncAxis.x, CncAxis.y, CncAxis.z},
      toolId: 'T0101',
    );
    final changed = ManufacturingJob(
      id: job.id,
      name: job.name,
      units: job.units,
      machineProfileId: job.machineProfileId,
      material: job.material,
      stockDescription: job.stockDescription,
      dimensions: job.dimensions,
      tools: job.tools,
      operations: [operation],
    );
    final audit = ManufacturingJobValidator.validate(
      changed,
      machine: MachineCapabilityProfile.haasDs30y,
    );
    expect(audit.mayPostProcess, isFalse);
    expect(audit.findings.any((f) => f.code == 'POST_AXIS_UNSUPPORTED'), isTrue);
  });

  test('nu permite fallback la un profil de mașină necunoscut', () {
    final audit = ManufacturingJobValidator.validate(
      validJob(),
      machine: null,
    );
    expect(audit.mayPostProcess, isFalse);
    expect(audit.findings.any((f) => f.code == 'MACHINE_PROFILE'), isTrue);
  });

  test('canonical JSON păstrează proveniența cotelor', () {
    final json = validJob().canonicalJson();
    expect(json, contains('drawingPrinted'));
    expect(json, contains('operator_confirmed'));
    expect(json, contains('haas_ds30y'));
  });
}
