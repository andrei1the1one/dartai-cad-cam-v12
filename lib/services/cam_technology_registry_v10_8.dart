/// DartAi CAM Technology Registry v10.8.0
///
/// Defines technology-specific planning contracts and fail-closed release
/// checks. This module produces planning/preview metadata only; it does not
/// emit executable NC code or claim OEM postprocessor qualification.
enum CamTechnologyV108 {
  turning,
  milling,
  wireEdm,
  sinkerEdm,
  laser,
  plasma,
  waterjet,
  additiveFdm,
  additiveResin,
  additivePowderBed,
}

enum CamPathKindV108 { profile2d, pocket2d5, drilling, wireContour, sheetContour, layerDeposition }

enum CamReleaseStateV108 { previewOnly, blocked, qualified }

class TechnologyDefinitionV108 {
  const TechnologyDefinitionV108({
    required this.id,
    required this.label,
    required this.pathKinds,
    required this.requiredParameters,
    required this.axes,
    required this.requiresTool,
    required this.requiresMaterial,
    required this.requiresMachineFingerprint,
  });

  final CamTechnologyV108 id;
  final String label;
  final Set<CamPathKindV108> pathKinds;
  final Set<String> requiredParameters;
  final Set<String> axes;
  final bool requiresTool;
  final bool requiresMaterial;
  final bool requiresMachineFingerprint;
}

class CamTechnologyRegistryV108 {
  static const definitions = <TechnologyDefinitionV108>[
    TechnologyDefinitionV108(id: CamTechnologyV108.turning, label: 'Strunjire', pathKinds: {CamPathKindV108.profile2d}, requiredParameters: {'stock_diameter_mm', 'cut_depth_mm'}, axes: {'X', 'Z'}, requiresTool: true, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.milling, label: 'Frezare', pathKinds: {CamPathKindV108.pocket2d5, CamPathKindV108.drilling, CamPathKindV108.profile2d}, requiredParameters: {'stepdown_mm', 'stepover_percent'}, axes: {'X', 'Y', 'Z'}, requiresTool: true, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.wireEdm, label: 'EDM cu fir', pathKinds: {CamPathKindV108.wireContour}, requiredParameters: {'wire_diameter_mm', 'dielectric', 'workpiece_thickness_mm'}, axes: {'X', 'Y', 'U', 'V'}, requiresTool: false, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.sinkerEdm, label: 'EDM cu electrod', pathKinds: {CamPathKindV108.profile2d}, requiredParameters: {'electrode_id', 'spark_gap_mm'}, axes: {'X', 'Y', 'Z'}, requiresTool: true, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.laser, label: 'Laser', pathKinds: {CamPathKindV108.sheetContour}, requiredParameters: {'power_w', 'assist_gas', 'kerf_mm'}, axes: {'X', 'Y', 'Z'}, requiresTool: false, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.plasma, label: 'Plasmă', pathKinds: {CamPathKindV108.sheetContour}, requiredParameters: {'current_a', 'cut_height_mm', 'kerf_mm'}, axes: {'X', 'Y', 'Z'}, requiresTool: false, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.waterjet, label: 'Waterjet', pathKinds: {CamPathKindV108.sheetContour}, requiredParameters: {'pressure_bar', 'abrasive_flow_kg_min', 'kerf_mm'}, axes: {'X', 'Y', 'Z'}, requiresTool: false, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.additiveFdm, label: 'Imprimare 3D FDM', pathKinds: {CamPathKindV108.layerDeposition}, requiredParameters: {'nozzle_diameter_mm', 'layer_height_mm', 'extrusion_width_mm'}, axes: {'X', 'Y', 'Z', 'E'}, requiresTool: true, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.additiveResin, label: 'Imprimare 3D rășină', pathKinds: {CamPathKindV108.layerDeposition}, requiredParameters: {'layer_height_mm', 'exposure_s', 'resin_id'}, axes: {'Z'}, requiresTool: false, requiresMaterial: true, requiresMachineFingerprint: true),
    TechnologyDefinitionV108(id: CamTechnologyV108.additivePowderBed, label: 'Fuziune pat pulbere', pathKinds: {CamPathKindV108.layerDeposition}, requiredParameters: {'layer_height_mm', 'laser_power_w', 'scan_speed_mm_s', 'powder_id'}, axes: {'X', 'Y', 'Z'}, requiresTool: false, requiresMaterial: true, requiresMachineFingerprint: true),
  ];

  static TechnologyDefinitionV108 byId(CamTechnologyV108 id) =>
      definitions.firstWhere((d) => d.id == id);
}

class CamJobRequestV108 {
  const CamJobRequestV108({
    required this.technology,
    required this.pathKind,
    required this.parameters,
    required this.machineFingerprint,
    required this.materialId,
    this.toolId,
    this.postprocessorId,
    this.postprocessorQualified = false,
    this.referenceTestsPassed = false,
    this.independentSimulationPassed = false,
    this.operatorApproved = false,
  });

  final CamTechnologyV108 technology;
  final CamPathKindV108 pathKind;
  final Map<String, double> parameters;
  final String? machineFingerprint;
  final String? materialId;
  final String? toolId;
  final String? postprocessorId;
  final bool postprocessorQualified;
  final bool referenceTestsPassed;
  final bool independentSimulationPassed;
  final bool operatorApproved;
}

class CamPreflightResultV108 {
  const CamPreflightResultV108({required this.state, required this.errors, required this.warnings, required this.definition});
  final CamReleaseStateV108 state;
  final List<String> errors;
  final List<String> warnings;
  final TechnologyDefinitionV108 definition;
  bool get canReleaseNc => state == CamReleaseStateV108.qualified;
}

class CamPreflightV108 {
  static CamPreflightResultV108 validate(CamJobRequestV108 job) {
    final d = CamTechnologyRegistryV108.byId(job.technology);
    final errors = <String>[];
    final warnings = <String>[];
    if (!d.pathKinds.contains(job.pathKind)) errors.add('Strategia geometrică incompatibilă cu tehnologia ${d.label}.');
    for (final key in d.requiredParameters) {
      final value = job.parameters[key];
      if (value == null || !value.isFinite || value <= 0) errors.add('Parametru obligatoriu lipsă sau invalid: $key.');
    }
    if (d.requiresTool && (job.toolId == null || job.toolId!.trim().isEmpty)) errors.add('Scula/electrodul nu este definit.');
    if (d.requiresMaterial && (job.materialId == null || job.materialId!.trim().isEmpty)) errors.add('Materialul nu este definit.');
    if (d.requiresMachineFingerprint && (job.machineFingerprint == null || job.machineFingerprint!.trim().isEmpty)) errors.add('Fingerprint-ul exact al utilajului lipsește.');
    if (job.postprocessorId == null || job.postprocessorId!.trim().isEmpty) errors.add('Postprocesorul dedicat nu este selectat.');
    if (!job.postprocessorQualified) errors.add('Postprocesorul nu este calificat pentru configurația exactă.');
    if (!job.referenceTestsPassed) errors.add('Testele de referință ale postprocesorului nu au trecut.');
    if (!job.independentSimulationPassed) errors.add('Simularea independentă nu este confirmată.');
    if (!job.operatorApproved) errors.add('Aprobarea operatorului/responsabilului tehnologic lipsește.');
    warnings.add('Versiunea 10.8 validează contractul tehnologic; nu generează NC executabil.');
    warnings.add('Verifică separat cinematică, fixare, scule, offseturi, limite și condițiile OEM.');
    final state = errors.isNotEmpty ? CamReleaseStateV108.blocked : CamReleaseStateV108.qualified;
    return CamPreflightResultV108(state: state, errors: List.unmodifiable(errors), warnings: List.unmodifiable(warnings), definition: d);
  }
}
