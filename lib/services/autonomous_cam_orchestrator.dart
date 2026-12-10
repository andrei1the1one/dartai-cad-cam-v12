import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_settings.dart';
import 'embedded_ai_runtime.dart';
import 'drawing_extractor.dart';
import 'drawing_review.dart';

/// AI orchestration layer. It produces a reviewable manufacturing plan;
/// it does not directly emit or certify machine-ready G-code.
class AutonomousCamOrchestrator {
  AutonomousCamOrchestrator(this.settings, {http.Client? client})
      : _client = client ?? http.Client();

  final AiSettings settings;
  final http.Client _client;
  final EmbeddedAiRuntime _embeddedRuntime = EmbeddedAiRuntime.instance;

  static const _systemPrompt = '''
Ești coordonatorul tehnologic DartAi CaD/CaM. Primești date extrase dintr-un
 desen tehnic și configurația unei mașini. Returnează STRICT JSON în română,
 fără markdown, cu schema:
{
 "part_summary": string,
 "assumptions": [string],
 "missing_information": [string],
 "operations": [
  {"order": number, "operation": string, "feature": string,
   "tool_type": string, "reason": string, "risk": "low"|"medium"|"high"}
 ],
 "tooling_suggestions": [
  {"operation": string, "tool_family": string, "insert_suggestion": string,
   "holder_notes": string}
 ],
 "process_parameters": [
  {"operation": string, "vc_m_min": number|null,
   "feed_mm_rev": number|null, "doc_mm_radial": number|null,
   "basis": string}
 ],
 "machine_checks": [string],
 "warnings": [string],
 "operator_approval_required": true
}
Reguli obligatorii:
- Nu inventa cote, material, scule existente, opțiuni mașină sau coduri M.
- Dacă materialul/scula/geometria nu sunt cunoscute, lasă parametrii null
  și explică informația lipsă.
- Parametrii propuși sunt orientativi, nu valori validate pentru utilaj.
- Nu propune operații pe axele C/Y sau scule antrenate decât dacă desenul,
  profilul mașinii și configurația controlerului le justifică explicit.
- Identifică orice canal, degajare, contrapantă, filet sau toleranță care
  nu este suportată de generatorul actual.
- Nu declara programul sigur și nu pretinde că ai simulat coliziuni.
''';

  Future<Map<String, dynamic>> createPlan({
    required ExtractionResult drawing,
    required String machineName,
    required String controller,
    required bool hasYAxis,
    required bool hasLiveTooling,
    required bool hasSubSpindle,
  }) async {
    final drawingReview = DrawingReview.inspect(drawing);
    if (!drawingReview.canProceedToCam) {
      final blockers = drawingReview.findings
          .where((finding) => finding.severity == ReviewSeverity.blocking)
          .map((finding) => finding.message)
          .toSet()
          .join('\n- ');
      throw AiException(
        'Planificarea CAM este blocată de verificarea desenului. '
        'Corectează datele și reia analiza:\n- $blockers',
      );
    }
    if (settings.provider.needsKey && settings.apiKey.trim().isEmpty) {
      throw AiException('Configurează cheia API în Setări AI.');
    }
    final input = {
      'drawing': {
        'name': drawing.name,
        'material': drawing.material,
        'stock_diameter_mm': drawing.stockDiameter,
        'total_length_mm': drawing.totalLength,
        'outer_profile': drawing.profile.map((p) => {'d': p.d, 'z': p.z}).toList(),
        'bore_profile': drawing.boreProfile.map((p) => {'d': p.d, 'z': p.z}).toList(),
        'external_thread': drawing.thread == null ? null : {
          'major_diameter': drawing.thread!.majorDiameter,
          'pitch': drawing.thread!.pitch,
          'length': drawing.thread!.length,
          'start_z': drawing.thread!.startZ,
        },
        'internal_thread_present': drawing.innerThread != null,
        'notes': drawing.notes,
        'unreadable': drawing.unreadable,
        'structural_review': {
          'status': 'passed_limited_checks',
          'warnings': drawingReview.findings
              .where((finding) => finding.severity == ReviewSeverity.warning)
              .map((finding) => finding.message)
              .toList(),
          'limitations': 'Nu reprezintă validare dimensională completă sau certificare de siguranță CNC.',
        },
      },
      'machine': {
        'name': machineName,
        'controller': controller,
        'y_axis': hasYAxis,
        'live_tooling': hasLiveTooling,
        'sub_spindle': hasSubSpindle,
      },
      'current_generator_capabilities': [
        'facing', 'external roughing', 'profile finishing',
        'external threading', 'limited stepped boring',
        'internal threading', 'parting off'
      ],
      'known_generator_limits': [
        'No live-tool milling/drilling cycles', 'No C/Y-axis interpolation',
        'No sub-spindle transfer', 'No grooves or undercuts',
        'No tool-nose radius compensation', 'No machine kinematic collision simulation'
      ]
    };
    // Three deliberate AI passes: process planning, independent critique,
    // then synthesis. The reviewer is instructed to challenge unsupported
    // assumptions rather than simply approve the first answer.
    final draft = _decodeObject(await _ask(_systemPrompt, jsonEncode(input)));
    final reviewPrompt = '''Ești auditor tehnologic CNC independent. Verifică planul propus
față de datele sursă și limitele mașinii. Caută cote inventate, operații
nesuportate, parametri fără bază, riscuri de prindere/degajare și informații
lipsă. Returnează STRICT JSON: {"issues":[string],"unsupported_operations":[string],
"missing_checks":[string],"review_status":"needs_review"}. Nu aproba automat.''';
    final review = _decodeObject(await _ask(reviewPrompt, jsonEncode({
      'source': input,
      'draft_plan': draft,
    })));
    const synthesisPrompt = '''Ești coordonatorul final DartAi CaD/CaM. Unește planul și auditul
într-un singur JSON valid, păstrând schema din instrucțiunile inițiale.
Adaugă în plus cheia "independent_review" cu obiectul auditului.
Nu elimina avertismentele și nu transforma necunoscutele în presupuneri.
operator_approval_required trebuie să fie true.''';
    final parsed = _decodeObject(await _ask(
      '$_systemPrompt\n$synthesisPrompt',
      jsonEncode({'source': input, 'draft_plan': draft, 'independent_review': review}),
    ));
    parsed['workflow_status'] = 'plan_ready_for_engineer_review';
    parsed['source_machine'] = machineName;
    parsed['generated_at_utc'] = DateTime.now().toUtc().toIso8601String();
    return parsed;
  }

  Future<String> _ask(String system, String user) async {
    final base = settings.ollamaUrl.replaceAll(RegExp(r'/+$'), '');
    late final Uri uri;
    late final Map<String, String> headers;
    late final Map<String, dynamic> body;
    switch (settings.provider) {
      case AiProvider.openai:
        uri = Uri.parse('https://api.openai.com/v1/chat/completions');
        headers = {'content-type': 'application/json', 'authorization': 'Bearer ${settings.apiKey}'};
        body = {'model': settings.effectiveModel, 'response_format': {'type': 'json_object'},
          'messages': [{'role': 'system', 'content': system}, {'role': 'user', 'content': user}]};
      case AiProvider.anthropic:
        uri = Uri.parse('https://api.anthropic.com/v1/messages');
        headers = {'content-type': 'application/json', 'x-api-key': settings.apiKey, 'anthropic-version': '2023-06-01'};
        body = {'model': settings.effectiveModel, 'max_tokens': 5000,
          'system': system, 'messages': [{'role': 'user', 'content': user}]};
      case AiProvider.ollama:
        uri = Uri.parse('$base/api/chat');
        headers = {'content-type': 'application/json'};
        body = {'model': settings.effectiveModel, 'stream': false, 'format': 'json',
          'messages': [{'role': 'system', 'content': system}, {'role': 'user', 'content': user}]};
      case AiProvider.embedded:
        return _embeddedRuntime.complete(modelPath: settings.effectiveModel, system: system, prompt: user, maxTokens: 4096);
    }
    final http.Response response;
    try {
      response = await _client.post(uri, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 180));
    } catch (e) {
      throw AiException('Conexiunea cu AI a eșuat: $e');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = response.body.length > 500 ? '${response.body.substring(0, 500)}…' : response.body;
      throw AiException('AI HTTP ${response.statusCode}: $detail');
    }
    final envelope = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    switch (settings.provider) {
      case AiProvider.openai:
        final choices = envelope['choices'] as List? ?? const [];
        if (choices.isEmpty) throw AiException('OpenAI a returnat un răspuns gol.');
        return (choices.first as Map)['message']['content'].toString();
      case AiProvider.anthropic:
        final content = envelope['content'] as List? ?? const [];
        return content.whereType<Map>().where((v) => v['type'] == 'text')
            .map((v) => v['text'].toString()).join('\n');
      case AiProvider.ollama:
        return ((envelope['message'] as Map?)?['content'] ?? '').toString();
      case AiProvider.embedded:
        throw StateError('Rutare internă invalidă pentru AI integrat.');
    }
  }

  Map<String, dynamic> _decodeObject(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '');
    }
    try {
      final value = jsonDecode(text);
      if (value is Map<String, dynamic>) return value;
    } catch (_) {
      // A clear error is more useful than silently accepting malformed plans.
    }
    throw AiException('AI a returnat un plan care nu este JSON valid. Reîncearcă.');
  }
}
