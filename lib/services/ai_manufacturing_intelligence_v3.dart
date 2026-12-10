import 'dart:convert';

/// Evidence-first DartAi v3 boundary. Suggestions are never machine instructions.
class AiV3Evidence {
  const AiV3Evidence({required this.sourceId, required this.value, required this.confidence, required this.status});
  final String sourceId, value, status;
  final double confidence;
  Map<String, Object> toJson() => {'source_id': sourceId, 'value': value, 'confidence': confidence, 'status': status};
}

class AiV3Report {
  const AiV3Report({required this.status, required this.evidence, required this.risks, required this.actions, this.missingInputs = const []});
  final String status;
  final List<AiV3Evidence> evidence;
  final List<String> risks, actions, missingInputs;
  bool get blocked => risks.isNotEmpty || missingInputs.isNotEmpty;
  Map<String, Object> toJson() => {
    'schema': 'dartai.ai.manufacturing_intelligence.v3', 'status': status,
    'evidence': evidence.map((e) => e.toJson()).toList(), 'risk_flags': risks,
    'missing_inputs': missingInputs, 'proposed_actions': actions,
    'decision': 'human_engineering_review_required', 'nc_generation_allowed': false,
  };
  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());
}

class AiManufacturingIntelligenceV3 {
  static const _controllers = ['FANUC','SINUMERIK','HEIDENHAIN','MAZATROL','OKUMA OSP','HAAS NGC','MITSUBISHI','SYNTEC','GSK','LINUXCNC','GRBL','BECKHOFF','BOSCH REXROTH','NUM'];
  AiV3Report reviewDocumentText(String text, {required String sourceId}) {
    final upper = text.toUpperCase();
    final evidence = _controllers.where(upper.contains).map((c) => AiV3Evidence(sourceId: sourceId, value: 'Controler candidat: $c', confidence: .55, status: 'candidate_requires_confirmation')).toList();
    final risks = <String>['Extracția textuală nu certifică datele OEM sau configurația fizică.', 'Confirmă manualul, revizia și pagina sursă pentru fiecare valoare.'];
    if (evidence.isEmpty) risks.add('Nu a fost identificat niciun controler cunoscut.');
    return AiV3Report(status: 'review_required', evidence: evidence, risks: risks, actions: const ['Verifică modelul și versiunea controlerului.', 'Atașează referințe OEM pentru axe și opțiuni.', 'Solicită aprobarea inginerului înainte de folosirea datelor.']);
  }

  AiV3Report evaluateRelease({required bool drawingApproved, required bool materialGradeConfirmed, required bool machineReleased, required bool workholdingConfirmed, required bool simulationPassed, required bool postprocessorQualified}) {
    final missing = <String>[]; final risks = <String>[];
    if (!drawingApproved) missing.add('Desen/cote aprobate');
    if (!materialGradeConfirmed) missing.add('Grad exact material confirmat');
    if (!machineReleased) risks.add('Profilul utilajului nu este eliberat pentru producție.');
    if (!workholdingConfirmed) risks.add('Prinderea și originea nu sunt confirmate.');
    if (!simulationPassed) risks.add('Simularea nu are rezultat PASS documentat.');
    if (!postprocessorQualified) risks.add('Postprocesorul nu este calificat pentru configurația exactă.');
    return AiV3Report(status: missing.isEmpty && risks.isEmpty ? 'engineering_review_ready' : 'blocked_pending_validation', evidence: const [], risks: risks, missingInputs: missing,
      actions: const ['Verifică geometria și toleranțele.', 'Confirmă setup-ul, sculele și documentația OEM.', 'Obține aprobarea responsabilului de proces.']);
  }
}
