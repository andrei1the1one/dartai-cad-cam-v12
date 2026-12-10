import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'ai_settings.dart';
import 'embedded_ai_runtime.dart';

/// Conversational technical copilot. It returns advice only; it cannot start a
/// machine, bypass drawing review, or release NC code to production.
class AiWorkbenchV12 {
  AiWorkbenchV12(this.settings, {http.Client? client})
      : _client = client ?? http.Client();

  final AiSettings settings;
  final http.Client _client;
  final EmbeddedAiRuntime _embedded = EmbeddedAiRuntime.instance;

  static const String systemPrompt = '''
Ești DartAi Industrial Copilot v12, asistent CAD/CAM pentru operatori și
programatori CNC. Răspunde în română dacă utilizatorul nu cere altă limbă.
Fii concis, tehnic și obiectiv. Separă faptele confirmate, ipotezele și
necunoscutele. Nu inventa cote, toleranțe, materiale, scule, portscule,
regimuri de așchiere, opțiuni de mașină, coduri M sau configurații de controler.
Când lipsesc date, cere-le explicit. Nu prezenta G-code generat de AI ca fiind
sigur pentru producție. Nu afirma că ai simulat coliziuni dacă nu există o
simulare geometrică verificată. Orice program NC trebuie trecut prin generatorul
și validatorul determinist DartAi, postprocesorul exact al utilajului și
verificarea operatorului. Nu executa acțiuni externe și nu pretinde control
asupra utilajului. Pentru siguranță, recomandă verificare offline/dry-run.
''';

  Future<String> reply({required String prompt, required List<Map<String, String>> history}) async {
    final question = prompt.trim();
    if (question.isEmpty) throw ArgumentError('Scrie o întrebare.');
    if (settings.provider.needsKey && settings.apiKey.trim().isEmpty) {
      throw StateError('Configurează cheia API în Setări → AI.');
    }
    if (settings.provider == AiProvider.embedded) {
      final model = settings.effectiveModel;
      if (model.isEmpty) {
        throw StateError('Selectează un model GGUF compatibil în Setări → AI. Modelul nu este inclus în APK.');
      }
      final transcript = history.map((m) => '${m['role']}: ${m['content']}').join('\n');
      return _embedded.complete(
        modelPath: model,
        projectorPath: settings.localProjectorPath,
        system: systemPrompt,
        prompt: '$transcript\nuser: $question\nassistant:',
        maxTokens: 1200,
      );
    }

    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
      ...history.take(16),
      {'role': 'user', 'content': question},
    ];
    late Uri uri;
    late Map<String, String> headers;
    late Map<String, dynamic> body;
    switch (settings.provider) {
      case AiProvider.openai:
        uri = Uri.parse('https://api.openai.com/v1/chat/completions');
        headers = {'content-type': 'application/json', 'authorization': 'Bearer ${settings.apiKey}'};
        body = {'model': settings.effectiveModel, 'messages': messages, 'temperature': 0.2};
      case AiProvider.anthropic:
        uri = Uri.parse('https://api.anthropic.com/v1/messages');
        headers = {'content-type': 'application/json', 'x-api-key': settings.apiKey, 'anthropic-version': '2023-06-01'};
        body = {'model': settings.effectiveModel, 'max_tokens': 1400,
          'system': systemPrompt,
          'messages': [...history.take(16), {'role': 'user', 'content': question}]};
      case AiProvider.ollama:
        final base = settings.ollamaUrl.replaceFirst(RegExp(r'/+$'), '');
        uri = Uri.parse('$base/api/chat');
        headers = {'content-type': 'application/json'};
        body = {'model': settings.effectiveModel, 'stream': false,
          'messages': messages};
      case AiProvider.embedded:
        throw StateError('Rutare AI local invalidă.');
    }
    final response = await _client.post(uri, headers: headers, body: jsonEncode(body))
        .timeout(const Duration(minutes: 3));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = response.body.length > 400 ? '${response.body.substring(0, 400)}…' : response.body;
      throw HttpException('AI HTTP ${response.statusCode}: $detail');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    String answer;
    switch (settings.provider) {
      case AiProvider.openai:
        final choices = data['choices'] as List? ?? const [];
        if (choices.isEmpty) throw const FormatException('Răspuns AI gol.');
        answer = ((choices.first as Map)['message'] as Map)['content'].toString();
      case AiProvider.anthropic:
        final blocks = data['content'] as List? ?? const [];
        answer = blocks.whereType<Map>().where((b) => b['type'] == 'text')
            .map((b) => b['text'].toString()).join('\n');
      case AiProvider.ollama:
        answer = ((data['message'] as Map?)?['content'] ?? '').toString();
      case AiProvider.embedded:
        answer = '';
    }
    if (answer.trim().isEmpty) throw const FormatException('AI nu a returnat text.');
    return answer.trim();
  }

  Future<String> diagnose() async {
    switch (settings.provider) {
      case AiProvider.embedded:
        final path = settings.effectiveModel;
        if (path.isEmpty) return 'AI local: model GGUF neconfigurat.';
        if (!await File(path).exists()) return 'AI local: fișierul model nu există: $path';
        return 'Fișier GGUF găsit. Runtime-ul va încărca modelul la prima solicitare; compatibilitatea depinde de arhitectură și memoria disponibilă.';
      case AiProvider.ollama:
        final uri = Uri.parse('${settings.ollamaUrl.replaceFirst(RegExp(r'/+$'), '')}/api/tags');
        final res = await _client.get(uri).timeout(const Duration(seconds: 12));
        if (res.statusCode != 200) return 'Ollama răspunde cu HTTP ${res.statusCode}.';
        return 'Ollama accesibil. Model configurat: ${settings.effectiveModel}.';
      case AiProvider.openai:
      case AiProvider.anthropic:
        return settings.apiKey.trim().isEmpty
            ? 'Cheia API lipsește. Configureaz-o în Setări → AI.'
            : 'Cheia API este salvată local în stocarea securizată. Conectivitatea se verifică la prima solicitare.';
    }
  }
}
