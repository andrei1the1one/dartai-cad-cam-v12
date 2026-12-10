import 'dart:convert';

/// Explainable AI copilot boundary for v2.9.
/// This service creates reviewable engineering suggestions only; it does not emit NC.
class AiEvidence {
  const AiEvidence({required this.source, required this.value, required this.confidence, required this.needsReview});
  final String source;
  final String value;
  final double confidence;
  final bool needsReview;
  Map<String, Object> toJson() => {'source': source, 'value': value, 'confidence': confidence, 'needs_review': needsReview};
}

class AiCopilotResult {
  const AiCopilotResult({required this.status, required this.summary, required this.evidence, required this.risks, this.proposedActions = const []});
  final String status;
  final String summary;
  final List<AiEvidence> evidence;
  final List<String> risks;
  final List<String> proposedActions;
  bool get requiresHumanReview => evidence.any((e) => e.needsReview) || risks.isNotEmpty;
  Map<String, Object> toJson() => {
    'schema': 'dartai.ai.copilot_result.v2_9', 'status': status, 'summary': summary,
    'evidence': evidence.map((e) => e.toJson()).toList(), 'risks': risks,
    'proposed_actions': proposedActions, 'nc_generation_allowed': false,
  };
  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());
}

class AiCopilotV29 {
  AiCopilotResult reviewMachineText(String text, {required String sourceRef}) {
    final upper = text.toUpperCase();
    final controllers = <String>['FANUC', 'SINUMERIK', 'HEIDENHAIN', 'MAZATROL', 'OSP', 'HAAS NGC', 'MITSUBISHI', 'SYNTEC', 'GSK', 'LINUXCNC', 'GRBL'];
    final found = controllers.where(upper.contains).toList();
    final evidence = found.map((v) => AiEvidence(source: sourceRef, value: 'Controller candidate: $v', confidence: 0.65, needsReview: true)).toList();
    final risks = <String>['Extracția textuală nu confirmă configurația fizică a utilajului.', 'Verifică fiecare identificator și valoare în manualul OEM și pe utilaj.'];
    if (found.isEmpty) risks.add('Controlerul nu a putut fi identificat în text.');
    return AiCopilotResult(status: 'review_required', summary: 'Au fost identificate ${found.length} indicii de controler.', evidence: evidence, risks: risks,
      proposedActions: const ['Confirmă producătorul, modelul și versiunea controlerului.', 'Atașează referința paginii OEM pentru fiecare parametru.', 'Completează profilul exact al utilajului.']);
  }

  AiCopilotResult planManufacturingJob({required bool drawingApproved, required bool machineReleased, required bool postprocessorQualified, required bool simulationPassed, required bool materialGradeConfirmed}) {
    final risks = <String>[];
    if (!drawingApproved) risks.add('Desenul și cotele nu sunt aprobate.');
    if (!machineReleased) risks.add('Profilul utilajului nu este eliberat pentru producție.');
    if (!postprocessorQualified) risks.add('Postprocesorul nu este calificat pentru configurația exactă.');
    if (!simulationPassed) risks.add('Simularea nu are rezultat PASS documentat.');
    if (!materialGradeConfirmed) risks.add('Gradul exact al materialului nu este confirmat.');
    return AiCopilotResult(status: risks.isEmpty ? 'engineering_review_ready' : 'blocked_pending_validation', summary: 'Plan preliminar de proces; nu reprezintă instrucțiuni NC.', evidence: const [], risks: risks,
      proposedActions: const ['Verifică prinderea și bazele.', 'Confirmă sculele și parametrii din surse aprobate.', 'Rulează simularea și verifică postprocesorul.']);
  }
}
