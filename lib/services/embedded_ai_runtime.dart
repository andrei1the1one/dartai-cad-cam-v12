import 'dart:io';

import 'package:llamadart/llamadart.dart';

/// On-device GGUF runtime. No network request is made by this service.
/// The user supplies a compatible local model; vision additionally requires
/// a compatible projector file and is checked at runtime.
class EmbeddedAiRuntime {
  EmbeddedAiRuntime._();
  static final EmbeddedAiRuntime instance = EmbeddedAiRuntime._();

  LlamaEngine? _engine;
  String? _loadedModel;
  String? _loadedProjector;

  bool get isLoaded => _engine != null;

  Future<void> load({required String modelPath, String? projectorPath}) async {
    final path = modelPath.trim();
    if (path.isEmpty) throw ArgumentError('Selectează un model GGUF local.');
    if (!await File(path).exists()) {
      throw FileSystemException('Fișierul modelului nu există', path);
    }
    final projector = projectorPath?.trim() ?? '';
    if (_loadedModel == path && _loadedProjector == projector && _engine != null) return;
    await dispose();
    final engine = LlamaEngine(LlamaBackend());
    try {
      await engine.loadModelSource(ModelSource.parse(path));
      if (projector.isNotEmpty) {
        if (!await File(projector).exists()) {
          throw FileSystemException('Fișierul projector nu există', projector);
        }
        await engine.loadMultimodalProjectorSource(ModelSource.parse(projector));
      }
      _engine = engine;
      _loadedModel = path;
      _loadedProjector = projector;
    } catch (_) {
      await engine.dispose();
      rethrow;
    }
  }

  Future<String> complete({
    required String modelPath,
    required String system,
    required String prompt,
    String? imagePath,
    String? projectorPath,
    int maxTokens = 2048,
  }) async {
    await load(modelPath: modelPath, projectorPath: projectorPath);
    final engine = _engine!;
    final LlamaChatMessage message;
    if (imagePath == null) {
      message = LlamaChatMessage.fromText(
        role: LlamaChatRole.user,
        text: '$system\n\n$prompt',
      );
    } else {
      if (!await engine.supportsVision) {
        throw StateError('Modelul încărcat nu raportează suport Vision. Încarcă un model multimodal și projector compatibil.');
      }
      message = LlamaChatMessage.withContent(
        role: LlamaChatRole.user,
        content: [
          LlamaTextContent('$system\n\n$prompt'),
          LlamaImageContent(path: imagePath),
        ],
      );
    }
    final output = StringBuffer();
    await for (final chunk in engine.create(
      [message],
      params: GenerationParams(maxTokens: maxTokens),
    )) {
      output.write(chunk.text);
    }
    final result = output.toString().trim();
    if (result.isEmpty) throw StateError('Modelul local nu a returnat text.');
    return result;
  }

  Future<void> dispose() async {
    final engine = _engine;
    _engine = null;
    _loadedModel = null;
    _loadedProjector = null;
    if (engine != null) await engine.dispose();
  }
}
