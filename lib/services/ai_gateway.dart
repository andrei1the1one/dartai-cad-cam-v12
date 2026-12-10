import 'dart:convert';
import 'package:http/http.dart' as http;

/// Transport-only AI gateway. AI output is advisory and must never be sent
/// directly to a machine. Deterministic CAM + postprocessor + validation follow.
class AiGateway {
  AiGateway({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<Map<String, dynamic>> openAiJson({required String apiKey, required String model, required String prompt}) async {
    if (apiKey.trim().isEmpty) throw ArgumentError('Lipsește cheia OpenAI.');
    final response = await _client.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {'Authorization': 'Bearer $apiKey', 'Content-Type': 'application/json'},
      body: jsonEncode({'model': model, 'response_format': {'type': 'json_object'}, 'messages': [
        {'role': 'system', 'content': 'Returnează JSON valid. Nu inventa cote sau date tehnologice.'},
        {'role': 'user', 'content': prompt},
      ]}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('OpenAI HTTP ${response.statusCode}: ${response.body}');
    }
    final outer = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = outer['choices'] as List<dynamic>;
    final content = ((choices.first as Map)['message'] as Map)['content'] as String;
    return jsonDecode(content) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> ollamaJson({required String baseUrl, required String model, required String prompt}) async {
    final response = await _client.post(
      Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/generate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'model': model, 'prompt': '$prompt\nReturnează exclusiv JSON valid.', 'stream': false, 'format': 'json'}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Ollama HTTP ${response.statusCode}: ${response.body}');
    }
    final outer = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonDecode(outer['response'] as String) as Map<String, dynamic>;
  }
}
