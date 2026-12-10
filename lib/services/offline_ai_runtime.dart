import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Local-only AI bridge. It never falls back to a cloud provider.
/// Supports Ollama's native chat API, including image inputs, and any
/// OpenAI-compatible local endpoint (llama.cpp server / LM Studio / Ollama).
class OfflineAiRuntime {
  OfflineAiRuntime({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<Map<String, dynamic>> ollamaTextJson({
    required Uri endpoint,
    required String model,
    required String prompt,
    Duration timeout = const Duration(minutes: 3),
  }) async {
    final uri = _join(endpoint, '/api/chat');
    final response = await _client
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': model,
              'stream': false,
              'format': 'json',
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': prompt},
              ],
            }))
        .timeout(timeout);
    _check(response, 'Ollama local');
    final outer = jsonDecode(response.body) as Map<String, dynamic>;
    final message = outer['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    if (content == null || content.trim().isEmpty) {
      throw const FormatException('Modelul local nu a returnat conținut.');
    }
    return _decodeJson(content);
  }

  Future<Map<String, dynamic>> ollamaVisionJson({
    required Uri endpoint,
    required String model,
    required String prompt,
    required List<int> imageBytes,
    Duration timeout = const Duration(minutes: 5),
  }) async {
    if (imageBytes.isEmpty) throw ArgumentError('Imaginea este goală.');
    final uri = _join(endpoint, '/api/chat');
    final response = await _client
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': model,
              'stream': false,
              'format': 'json',
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {
                  'role': 'user',
                  'content': prompt,
                  'images': [base64Encode(imageBytes)],
                },
              ],
            }))
        .timeout(timeout);
    _check(response, 'Ollama Vision local');
    final outer = jsonDecode(response.body) as Map<String, dynamic>;
    final content = (outer['message'] as Map<String, dynamic>?)?['content'] as String?;
    if (content == null || content.trim().isEmpty) {
      throw const FormatException('Modelul vision local nu a returnat conținut.');
    }
    return _decodeJson(content);
  }

  /// OpenAI-compatible local endpoint; baseUrl must point to a local/LAN
  /// inference server. No API key is required or sent by this method.
  Future<Map<String, dynamic>> openAiCompatibleLocalJson({
    required Uri baseUrl,
    required String model,
    required String prompt,
    Duration timeout = const Duration(minutes: 3),
  }) async {
    final uri = _join(baseUrl, '/v1/chat/completions');
    final response = await _client
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': model,
              'response_format': {'type': 'json_object'},
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': prompt},
              ],
            }))
        .timeout(timeout);
    _check(response, 'Runtime local compatibil OpenAI');
    final outer = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = outer['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw const FormatException('Runtime-ul local nu a returnat choices.');
    }
    final message = (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>;
    final content = message['content'] as String?;
    if (content == null || content.trim().isEmpty) {
      throw const FormatException('Runtime-ul local nu a returnat conținut.');
    }
    return _decodeJson(content);
  }

  static const _systemPrompt = '''Ești un asistent CAD/CAM. Returnează exclusiv JSON valid. Nu inventa cote, toleranțe, materiale, scule, limite de mașină sau regimuri de așchiere. Pentru date lipsă folosește null și listează explicit incertitudinile. Nu genera instrucțiuni NC considerate sigure pentru execuție.''';

  static Uri _join(Uri base, String path) {
    final normalized = base.toString().replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$normalized$path');
  }

  static void _check(http.Response response, String provider) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('$provider HTTP ${response.statusCode}: ${response.body}');
    }
  }

  static Map<String, dynamic> _decodeJson(String content) {
    final cleaned = content.trim().replaceFirst(RegExp(r'^```(?:json)?\s*'), '').replaceFirst(RegExp(r'\s*```$'), '');
    final decoded = jsonDecode(cleaned);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Răspunsul AI trebuie să fie un obiect JSON.');
    }
    return decoded;
  }
}
