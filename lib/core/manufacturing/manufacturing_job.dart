import 'dart:convert';

/// Proveniența unei cote. AI-ul nu poate transforma o valoare inferată
/// într-o cotă confirmată fără o acțiune explicită a operatorului.
enum DimensionOrigin {
  drawingPrinted,
  importedCad,
  operatorConfirmed,
  inferred,
}

enum CncAxis { x, y, z, a, b, c }

enum ManufacturingOperationKind {
  facing,
  turningProfile,
  externalThread,
  steppedBoring,
  internalThread,
  parting,
  drilling,
  pocketing,
  contouring,
  engraving,
  fiveAxis,
  wireEdm,
  laserCut,
  plasmaCut,
  waterjetCut,
  oxyFuelCut,
  laserEngrave,
  laserMark,
  wireEdmRough,
  wireEdmSkim,
  sinkerEdm,
  additiveDeposition,
  additiveTravel,
  additiveRetraction,
  resinExposure,
  powderBedFusion,
  robotLinearMove,
  robotCircularMove,
  probing,
  tapping,
  chamfering,
  adaptiveClearing,
  surfaceFinishing,
}

class SourcedDimension {
  const SourcedDimension({
    required this.id,
    required this.label,
    required this.value,
    required this.unit,
    required this.origin,
    this.sourceRef,
    this.operatorConfirmed = false,
    this.tolerancePlus,
    this.toleranceMinus,
  });

  final String id;
  final String label;
  final double value;
  final String unit;
  final DimensionOrigin origin;
  final String? sourceRef;
  final bool operatorConfirmed;
  final double? tolerancePlus;
  final double? toleranceMinus;

  bool get isConfirmed =>
      origin == DimensionOrigin.operatorConfirmed ||
      ((origin == DimensionOrigin.drawingPrinted ||
              origin == DimensionOrigin.importedCad) &&
          operatorConfirmed);

  Map<String, Object?> toJson() => {
        'id': id,
        'label': label,
        'value': value,
        'unit': unit,
        'origin': origin.name,
        'source_ref': sourceRef,
        'operator_confirmed': operatorConfirmed,
        'tolerance_plus': tolerancePlus,
        'tolerance_minus': toleranceMinus,
      };
}

class ToolDefinition {
  const ToolDefinition({
    required this.id,
    required this.label,
    required this.toolType,
    required this.diameterMm,
    this.cornerRadiusMm = 0,
    this.maxRpm,
    this.holderId,
  });

  final String id;
  final String label;
  final String toolType;
  final double diameterMm;
  final double cornerRadiusMm;
  final int? maxRpm;
  final String? holderId;

  Map<String, Object?> toJson() => {
        'id': id,
        'label': label,
        'tool_type': toolType,
        'diameter_mm': diameterMm,
        'corner_radius_mm': cornerRadiusMm,
        'max_rpm': maxRpm,
        'holder_id': holderId,
      };
}

/// Reprezintă doar capabilități declarate. Nu este model cinematic complet.
class MachineCapabilityProfile {
  const MachineCapabilityProfile({
    required this.id,
    required this.machineName,
    required this.controller,
    required this.availableAxes,
    required this.emitterAxes,
    required this.supportedOperations,
    required this.postProcessorId,
    this.maxSpindleRpm,
    this.machineValidated = false,
  });

  final String id;
  final String machineName;
  final String controller;
  final Set<CncAxis> availableAxes;
  final Set<CncAxis> emitterAxes;
  final Set<ManufacturingOperationKind> supportedOperations;
  final String postProcessorId;
  final int? maxSpindleRpm;
  final bool machineValidated;

  static const haasDs30y = MachineCapabilityProfile(
    id: 'haas_ds30y',
    machineName: 'Haas DS-30Y',
    controller: 'Haas NGC',
    availableAxes: {CncAxis.x, CncAxis.z, CncAxis.y, CncAxis.c},
    // Postul livrat în această bază generează numai strunjire X/Z.
    emitterAxes: {CncAxis.x, CncAxis.z},
    supportedOperations: {
      ManufacturingOperationKind.facing,
      ManufacturingOperationKind.turningProfile,
      ManufacturingOperationKind.externalThread,
      ManufacturingOperationKind.steppedBoring,
      ManufacturingOperationKind.internalThread,
      ManufacturingOperationKind.parting,
    },
    postProcessorId: 'haas_ds30y',
    machineValidated: false,
  );

  static const victorVturnA26y = MachineCapabilityProfile(
    id: 'victor_vturn_a26y_fanuc',
    machineName: 'Victor Vturn A26Y',
    controller: 'Fanuc 0i-TF',
    availableAxes: {CncAxis.x, CncAxis.z, CncAxis.y, CncAxis.c},
    // Configurația cunoscută nu are subarbore; emiterea actuală rămâne X/Z.
    emitterAxes: {CncAxis.x, CncAxis.z},
    supportedOperations: {
      ManufacturingOperationKind.facing,
      ManufacturingOperationKind.turningProfile,
      ManufacturingOperationKind.externalThread,
      ManufacturingOperationKind.steppedBoring,
      ManufacturingOperationKind.internalThread,
      ManufacturingOperationKind.parting,
    },
    postProcessorId: 'victor_vturn_a26y_fanuc',
    machineValidated: false,
  );
}

class ManufacturingOperation {
  const ManufacturingOperation({
    required this.id,
    required this.order,
    required this.kind,
    required this.label,
    required this.requiredAxes,
    required this.toolId,
    this.feedMmPerRev,
    this.surfaceSpeedMPerMin,
    this.spindleRpm,
    this.depthOfCutMm,
    this.enabled = true,
  });

  final String id;
  final int order;
  final ManufacturingOperationKind kind;
  final String label;
  final Set<CncAxis> requiredAxes;
  final String toolId;
  final double? feedMmPerRev;
  final double? surfaceSpeedMPerMin;
  final int? spindleRpm;
  final double? depthOfCutMm;
  final bool enabled;

  Map<String, Object?> toJson() => {
        'id': id,
        'order': order,
        'kind': kind.name,
        'label': label,
        'required_axes': requiredAxes.map((e) => e.name).toList()..sort(),
        'tool_id': toolId,
        'feed_mm_rev': feedMmPerRev,
        'surface_speed_m_min': surfaceSpeedMPerMin,
        'spindle_rpm': spindleRpm,
        'depth_of_cut_mm': depthOfCutMm,
        'enabled': enabled,
      };
}

class ManufacturingJob {
  const ManufacturingJob({
    required this.id,
    required this.name,
    required this.units,
    required this.machineProfileId,
    required this.material,
    required this.stockDescription,
    required this.dimensions,
    required this.tools,
    required this.operations,
    this.schemaVersion = 1,
  });

  final int schemaVersion;
  final String id;
  final String name;
  final String units;
  final String machineProfileId;
  final String material;
  final String stockDescription;
  final List<SourcedDimension> dimensions;
  final List<ToolDefinition> tools;
  final List<ManufacturingOperation> operations;

  String canonicalJson() => jsonEncode({
        'schema_version': schemaVersion,
        'id': id,
        'name': name,
        'units': units,
        'machine_profile_id': machineProfileId,
        'material': material,
        'stock_description': stockDescription,
        'dimensions': dimensions.map((e) => e.toJson()).toList(),
        'tools': tools.map((e) => e.toJson()).toList(),
        'operations': operations.map((e) => e.toJson()).toList(),
      });
}

enum JobFindingLevel { blocker, warning, info }

class JobFinding {
  const JobFinding(this.code, this.level, this.message, {this.reference});
  final String code;
  final JobFindingLevel level;
  final String message;
  final String? reference;
}

class ManufacturingJobAudit {
  const ManufacturingJobAudit(this.findings);
  final List<JobFinding> findings;

  int get blockers =>
      findings.where((f) => f.level == JobFindingLevel.blocker).length;
  int get warnings =>
      findings.where((f) => f.level == JobFindingLevel.warning).length;

  /// Permite doar trecerea la etapa de postprocesare. Nu certifică NC-ul.
  bool get mayPostProcess => blockers == 0;
}

/// Gate determinist pentru contractul CAM neutru. Nu generează G-code.
class ManufacturingJobValidator {
  static ManufacturingJobAudit validate(
    ManufacturingJob job, {
    required MachineCapabilityProfile? machine,
  }) {
    final findings = <JobFinding>[];

    void add(String code, JobFindingLevel level, String message,
        {String? reference}) {
      findings.add(JobFinding(code, level, message, reference: reference));
    }

    if (job.schemaVersion != 1) {
      add('SCHEMA_VERSION', JobFindingLevel.blocker,
          'Versiune de schemă nesuportată.');
    }
    if (job.id.trim().isEmpty || job.name.trim().isEmpty) {
      add('JOB_IDENTITY', JobFindingLevel.blocker,
          'Proiectul trebuie să aibă ID și nume.');
    }
    if (!{'mm', 'inch'}.contains(job.units)) {
      add('UNITS', JobFindingLevel.blocker,
          'Unitățile trebuie să fie mm sau inch.');
    }
    if (job.material.trim().isEmpty || job.stockDescription.trim().isEmpty) {
      add('STOCK_MATERIAL', JobFindingLevel.blocker,
          'Materialul și descrierea semifabricatului sunt obligatorii.');
    }
    if (machine == null) {
      add('MACHINE_PROFILE', JobFindingLevel.blocker,
          'Profilul mașinii nu este recunoscut. Nu se selectează un post implicit.');
    } else if (machine.id != job.machineProfileId) {
      add('MACHINE_MISMATCH', JobFindingLevel.blocker,
          'Profilul mașinii nu corespunde proiectului.');
    }

    final dimensionIds = <String>{};
    for (final dimension in job.dimensions) {
      if (!dimensionIds.add(dimension.id)) {
        add('DUPLICATE_DIMENSION_ID', JobFindingLevel.blocker,
            'ID de cotă duplicat: ${dimension.id}.');
      }
      if (!dimension.value.isFinite || dimension.value <= 0) {
        add('INVALID_DIMENSION', JobFindingLevel.blocker,
            'Cota ${dimension.label} trebuie să fie finită și pozitivă.',
            reference: dimension.id);
      }
      if (dimension.tolerancePlus != null &&
          (!dimension.tolerancePlus!.isFinite ||
              dimension.tolerancePlus! < 0)) {
        add('INVALID_TOLERANCE', JobFindingLevel.blocker,
            'Toleranța plus pentru ${dimension.label} este invalidă.',
            reference: dimension.id);
      }
      if (dimension.toleranceMinus != null &&
          (!dimension.toleranceMinus!.isFinite ||
              dimension.toleranceMinus! < 0)) {
        add('INVALID_TOLERANCE', JobFindingLevel.blocker,
            'Toleranța minus pentru ${dimension.label} este invalidă.',
            reference: dimension.id);
      }
      if (!dimension.isConfirmed) {
        add('UNCONFIRMED_DIMENSION', JobFindingLevel.blocker,
            'Cota ${dimension.label} nu este confirmată de operator.',
            reference: dimension.id);
      }
      if (dimension.origin == DimensionOrigin.drawingPrinted &&
          (dimension.sourceRef == null || dimension.sourceRef!.trim().isEmpty)) {
        add('MISSING_DIMENSION_SOURCE', JobFindingLevel.warning,
            'Cota ${dimension.label} nu are referință la desen.',
            reference: dimension.id);
      }
    }

    final toolIds = <String>{};
    for (final tool in job.tools) {
      if (!toolIds.add(tool.id)) {
        add('DUPLICATE_TOOL_ID', JobFindingLevel.blocker,
            'ID de sculă duplicat: ${tool.id}.');
      }
      if (tool.id.trim().isEmpty ||
          !tool.diameterMm.isFinite ||
          tool.diameterMm <= 0 ||
          !tool.cornerRadiusMm.isFinite ||
          tool.cornerRadiusMm < 0) {
        add('INVALID_TOOL', JobFindingLevel.blocker,
            'Definiția sculei ${tool.label} este invalidă.');
      }
      if (tool.maxRpm != null && tool.maxRpm! <= 0) {
        add('INVALID_TOOL_RPM', JobFindingLevel.blocker,
            'Turația maximă a sculei ${tool.label} trebuie să fie pozitivă.');
      }
    }

    final operationIds = <String>{};
    final orders = <int>{};
    for (final operation in job.operations.where((o) => o.enabled)) {
      if (!operationIds.add(operation.id) || !orders.add(operation.order)) {
        add('DUPLICATE_OPERATION', JobFindingLevel.blocker,
            'ID-ul și ordinea operațiilor trebuie să fie unice.',
            reference: operation.id);
      }
      if (operation.order < 1) {
        add('INVALID_OPERATION_ORDER', JobFindingLevel.blocker,
            'Ordinea operației trebuie să înceapă de la 1.',
            reference: operation.id);
      }
      if (!toolIds.contains(operation.toolId)) {
        add('UNKNOWN_TOOL', JobFindingLevel.blocker,
            'Operația ${operation.label} folosește o sculă nedefinită.',
            reference: operation.id);
      }
      if (machine != null) {
        if (!machine.supportedOperations.contains(operation.kind)) {
          add('UNSUPPORTED_OPERATION', JobFindingLevel.blocker,
              '${operation.kind.name} nu este implementată pentru profilul selectat.',
              reference: operation.id);
        }
        for (final axis in operation.requiredAxes) {
          if (!machine.availableAxes.contains(axis)) {
            add('MACHINE_AXIS_MISSING', JobFindingLevel.blocker,
                'Mașina nu declară axa ${axis.name.toUpperCase()}.',
                reference: operation.id);
          } else if (!machine.emitterAxes.contains(axis)) {
            add('POST_AXIS_UNSUPPORTED', JobFindingLevel.blocker,
                'Postprocesorul actual nu emite sigur axa ${axis.name.toUpperCase()}.',
                reference: operation.id);
          }
        }
        if (operation.spindleRpm != null &&
            operation.spindleRpm! <= 0) {
          add('INVALID_RPM', JobFindingLevel.blocker,
              'Turația trebuie să fie pozitivă.', reference: operation.id);
        } else if (operation.spindleRpm != null &&
            machine.maxSpindleRpm != null &&
            operation.spindleRpm! > machine.maxSpindleRpm!) {
          add('RPM_ABOVE_MACHINE_LIMIT', JobFindingLevel.blocker,
              'Turația depășește limita declarată a mașinii.',
              reference: operation.id);
        }
      }
      for (final entry in {
        'feed': operation.feedMmPerRev,
        'surface_speed': operation.surfaceSpeedMPerMin,
        'depth_of_cut': operation.depthOfCutMm,
      }.entries) {
        final value = entry.value;
        if (value != null && (!value.isFinite || value <= 0)) {
          add('INVALID_CUTTING_DATA', JobFindingLevel.blocker,
              '${entry.key} trebuie să fie finit și pozitiv.',
              reference: operation.id);
        }
      }
    }

    if (job.operations.where((o) => o.enabled).isEmpty) {
      add('NO_OPERATIONS', JobFindingLevel.blocker,
          'Nu există operații CAM active.');
    }
    if (machine != null && !machine.machineValidated) {
      add('MACHINE_NOT_VALIDATED', JobFindingLevel.warning,
          'Profilul mașinii nu este validat pe utilajul fizic.');
    }
    add('NO_COLLISION_CERTIFICATION', JobFindingLevel.warning,
        'Acest audit nu simulează cinematică, prinderi sau coliziuni.');
    return ManufacturingJobAudit(List.unmodifiable(findings));
  }
}
