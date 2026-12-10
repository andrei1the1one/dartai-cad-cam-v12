import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/turning_part.dart';
import 'ai_settings.dart';
import 'offline_ai_runtime.dart';
import 'embedded_ai_runtime.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AiException implements Exception {
  AiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ExtractionResult {
  const ExtractionResult({
    required this.name,
    required this.material,
    required this.stockDiameter,
    required this.totalLength,
    required this.profile,
    required this.thread,
    this.boreProfile = const [],
    this.innerThread,
    required this.notes,
    required this.unreadable,
    required this.rawText,
  });

  final String? name;
  final String? material;
  final double? stockDiameter;
  final double? totalLength;
  final List<ProfilePoint> profile;
  final ThreadSpec? thread;
  final List<ProfilePoint> boreProfile;
  final InnerThreadSpec? innerThread;
  final List<String> notes;
  final List<String> unreadable;
  final String rawText;
}

/// Trimite poza desenului la un model cu vedere și cere DOAR date structurate
/// (JSON). Rezultatul este un PROPUNERE: utilizatorul îl verifică și îl
/// corectează înainte să existe vreun G-code.
class DrawingExtractor {
  DrawingExtractor(this.settings, {http.Client? client, OfflineAiRuntime? offlineRuntime})
      : _client = client ?? http.Client(),
        _offlineRuntime = offlineRuntime ?? OfflineAiRuntime();

  final AiSettings settings;
  final http.Client _client;
  final OfflineAiRuntime _offlineRuntime;
  final EmbeddedAiRuntime _embeddedRuntime = EmbeddedAiRuntime.instance;

  static const String prompt = '''
You are reading a technical drawing of a turned (lathe) part.
Return ONLY one JSON object, no markdown, no commentary, with this shape:
{
  "part_name": string|null,
  "material": string|null,
  "stock_diameter": number|null,
  "total_length": number|null,
  "profile": [ {"d": number, "z": number}, ... ],
  "thread": {"major_diameter": number, "pitch": number, "length": number, "start_z": number} | null,
  "bore_profile": [ {"d": number, "z": number}, ... ],
  "internal_thread": {"major_diameter": number, "pitch": number, "length": number, "start_z": number} | null,
  "notes": [string],
  "unreadable": [string]
}
Rules:
- All dimensions in millimetres. Use a dot as decimal separator.
- Use ONLY values explicitly printed on the drawing. Never guess or compute
  missing values; use null and add a short entry to "unreadable" instead.
- "profile" is the OUTER silhouette of the finished part, ordered from the
  front face (z = 0) toward the chuck. "d" is the diameter, "z" is the
  distance from the front face as a NEGATIVE number (or 0 on the face).
  Include a point at every change of diameter or chamfer. Include a chamfer
  as two points. If the profile is not clear, return an empty array.
- "profile" and "thread" describe ONLY external, outer-diameter features.
- "bore_profile" is the finished INTERNAL hole, ordered from the front face
  (z = 0) toward the chuck, same conventions as "profile". It must be a
  stepped cylindrical bore whose diameter never increases going deeper. If the
  interior has grooves, undercuts, tapers going outward, drill-point cones or
  anything unclear, return an empty array and describe it in "notes". Do NOT
  report the pre-drill diameter: it is not on the drawing.
- Ignore grooves and undercuts on the outside, but mention them in "notes".
- "thread" only for an external thread, "internal_thread" only for an internal
  thread (its major_diameter is the nominal size, e.g. 24 for M24x2); otherwise null.
- "notes" and "unreadable" are short sentences in Romanian.
''';

  Future<ExtractionResult> extract({
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final b64 = base64Encode(bytes);
    final String text;
    switch (settings.provider) {
      case AiProvider.anthropic:
        text = await _anthropic(b64, mimeType);
      case AiProvider.openai:
        text = await _openai(b64, mimeType);
      case AiProvider.ollama:
        text = await _ollama(b64);
      case AiProvider.embedded:
        text = await _embeddedVision(bytes, mimeType);
    }
    return parse(text);
  }

  Future<String> _anthropic(String b64, String mime) async {
    final res = await _post(
      Uri.parse('https://api.anthropic.com/v1/messages'),
      {
        'content-type': 'application/json',
        'x-api-key': settings.apiKey,
        'anthropic-version': '2023-06-01',
      },
      {
        'model': settings.effectiveModel,
        'max_tokens': 4000,
        'messages': [
          {
            'role': 'user',
            'content': [
              {
                'type': 'image',
                'source': {'type': 'base64', 'media_type': mime, 'data': b64},
              },
              {'type': 'text', 'text': prompt},
            ],
          },
        ],
      },
    );
    final content = (res['content'] as List?) ?? const [];
    return content
        .whereType<Map>()
        .where((c) => c['type'] == 'text')
        .map((c) => c['text'].toString())
        .join('\n');
  }

  Future<String> _openai(String b64, String mime) async {
    final res = await _post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      {
        'content-type': 'application/json',
        'authorization': 'Bearer ${settings.apiKey}',
      },
      {
        'model': settings.effectiveModel,
        'response_format': {'type': 'json_object'},
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:$mime;base64,$b64'},
              },
            ],
          },
        ],
      },
    );
    final choices = (res['choices'] as List?) ?? const [];
    if (choices.isEmpty) throw AiException('Răspuns gol de la OpenAI.');
    return (choices.first['message']['content'] ?? '').toString();
  }


  Future<String> _embeddedVision(Uint8List bytes, String mimeType) async {
    final directory = await getTemporaryDirectory();
    final extension = mimeType == 'image/png' ? 'png' : mimeType == 'image/webp' ? 'webp' : 'jpg';
    final imageFile = File('${directory.path}/dartai_drawing_${DateTime.now().microsecondsSinceEpoch}.$extension');
    await imageFile.writeAsBytes(bytes, flush: true);
    try {
      return await _embeddedRuntime.complete(
        modelPath: settings.effectiveModel,
        system: 'Ești un inginer care extrage date din desene tehnice. Nu inventa cote.',
        prompt: prompt,
        imagePath: imageFile.path,
        projectorPath: settings.localProjectorPath,
        maxTokens: 4096,
      );
    } finally {
      if (await imageFile.exists()) await imageFile.delete();
    }
  }

  Future<String> _ollama(String b64) async {
    try {
      final result = await _offlineRuntime.ollamaVisionJson(
        endpoint: Uri.parse(settings.ollamaUrl),
        model: settings.effectiveModel,
        prompt: prompt,
        imageBytes: base64Decode(b64),
      );
      return jsonEncode(result);
    } catch (e) {
      throw AiException('Eroare AI offline (Ollama): $e');
    }
  }

  Future<Map<String, dynamic>> _post(
    Uri url,
    Map<String, String> headers,
    Map<String, dynamic> body,
  ) async {
    final http.Response res;
    try {
      res = await _client
          .post(url, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 180));
    } catch (e) {
      throw AiException('Nu m-am putut conecta la serviciul AI: $e');
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      var detail = res.body;
      if (detail.length > 400) detail = '${detail.substring(0, 400)}…';
      throw AiException('Eroare AI (HTTP ${res.statusCode}): $detail');
    }
    try {
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw AiException('Răspuns neașteptat de la serviciul AI.');
    }
  }

  static double? _num(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().trim().replaceAll(',', '.'));
  }

  static List<String> _strings(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : <String>[];

  static List<ProfilePoint> _points(dynamic raw) {
    final out = <ProfilePoint>[];
    if (raw is List) {
      for (final p in raw) {
        if (p is Map) {
          final d = _num(p['d']);
          final z = _num(p['z']);
          if (d != null && z != null) out.add(ProfilePoint(d, z));
        }
      }
    }
    return out;
  }

  /// [major, pitch, length, startZ] sau null dacă lipsește ceva esențial.
  static List<double>? _threadValues(dynamic t) {
    if (t is! Map) return null;
    final major = _num(t['major_diameter']);
    final pitch = _num(t['pitch']);
    final length = _num(t['length']);
    if (major == null || pitch == null || length == null) return null;
    return [major, pitch, length, _num(t['start_z']) ?? 0];
  }

  /// Extrage obiectul JSON din text (tolerant la text în jur) și îl validează
  /// ca structură. Valorile lipsă rămân null; nu se inventează nimic.
  static ExtractionResult parse(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw AiException('Modelul nu a întors date structurate (JSON).');
    }
    final Map<String, dynamic> j;
    try {
      j = jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
    } catch (_) {
      throw AiException('JSON invalid în răspunsul modelului.');
    }

    final profile = _points(j['profile']);
    final boreProfile = _points(j['bore_profile']);

    ThreadSpec? thread;
    final t = _threadValues(j['thread']);
    if (t != null) {
      thread = ThreadSpec(
        majorDiameter: t[0],
        pitch: t[1],
        length: t[2],
        startZ: t[3],
      );
    }
    InnerThreadSpec? innerThread;
    final it = _threadValues(j['internal_thread']);
    if (it != null) {
      innerThread = InnerThreadSpec(
        majorDiameter: it[0],
        pitch: it[1],
        length: it[2],
        startZ: it[3],
      );
    }

    return ExtractionResult(
      name: j['part_name']?.toString(),
      material: j['material']?.toString(),
      stockDiameter: _num(j['stock_diameter']),
      totalLength: _num(j['total_length']),
      profile: profile,
      thread: thread,
      boreProfile: boreProfile,
      innerThread: innerThread,
      notes: _strings(j['notes']),
      unreadable: _strings(j['unreadable']),
      rawText: text,
    );
  }
}
