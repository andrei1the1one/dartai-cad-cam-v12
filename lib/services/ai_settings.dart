import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum AiProvider { anthropic, openai, ollama, embedded }

extension AiProviderInfo on AiProvider {
  String get label {
    switch (this) {
      case AiProvider.anthropic:
        return 'Anthropic (Claude)';
      case AiProvider.openai:
        return 'OpenAI';
      case AiProvider.ollama:
        return 'Ollama (local, offline)';
      case AiProvider.embedded:
        return 'AI integrat pe dispozitiv (GGUF)';
    }
  }

  String get defaultModel {
    switch (this) {
      case AiProvider.anthropic:
        return 'claude-sonnet-5-5';
      case AiProvider.openai:
        return 'gpt-4o';
      case AiProvider.ollama:
        return 'qwen2.5vl:7b';
      case AiProvider.embedded:
        return '';
    }
  }

  bool get needsKey => this == AiProvider.openai || this == AiProvider.anthropic;
}

class AiSettings {
  const AiSettings({
    required this.provider,
    required this.apiKey,
    required this.model,
    required this.ollamaUrl,
    this.localProjectorPath = '',
  });

  final AiProvider provider;
  final String apiKey;
  final String model;
  final String ollamaUrl;
  final String localProjectorPath;

  static const AiSettings defaults = AiSettings(
    provider: AiProvider.embedded,
    apiKey: '',
    model: '',
    ollamaUrl: 'http://localhost:11434',
    localProjectorPath: '',
  );

  String get effectiveModel => model.trim().isEmpty ? provider.defaultModel : model.trim();
}

/// Cheile API se păstrează în stocarea securizată a sistemului
/// (Windows Credential Manager). Nu sunt scrise în cod și nu apar în proiecte.
class SettingsStore {
  SettingsStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _keyFor(AiProvider p) => 'ai_key_${p.name}';

  Future<AiSettings> load() async {
    final providerName = await _storage.read(key: 'ai_provider');
    final provider = AiProvider.values.firstWhere(
      (p) => p.name == providerName,
      orElse: () => AiProvider.embedded,
    );
    return AiSettings(
      provider: provider,
      apiKey: await _storage.read(key: _keyFor(provider)) ?? '',
      model: await _storage.read(key: 'ai_model_${provider.name}') ?? '',
      ollamaUrl: await _storage.read(key: 'ai_ollama_url') ??
          AiSettings.defaults.ollamaUrl,
      localProjectorPath: await _storage.read(key: 'ai_local_projector_path') ?? '',
    );
  }

  /// Încarcă cheia și modelul pentru un alt furnizor (la schimbarea în UI).
  Future<AiSettings> loadFor(AiProvider provider) async {
    final current = await load();
    return AiSettings(
      provider: provider,
      apiKey: await _storage.read(key: _keyFor(provider)) ?? '',
      model: await _storage.read(key: 'ai_model_${provider.name}') ?? '',
      ollamaUrl: current.ollamaUrl,
      localProjectorPath: await _storage.read(key: 'ai_local_projector_path') ?? '',
    );
  }

  Future<void> save(AiSettings s) async {
    await _storage.write(key: 'ai_provider', value: s.provider.name);
    await _storage.write(key: _keyFor(s.provider), value: s.apiKey.trim());
    await _storage.write(key: 'ai_model_${s.provider.name}', value: s.model.trim());
    await _storage.write(key: 'ai_ollama_url', value: s.ollamaUrl.trim());
    await _storage.write(key: 'ai_local_projector_path', value: s.localProjectorPath.trim());
  }
}
