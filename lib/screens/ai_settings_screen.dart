import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../i18n/app_locale.dart';

import '../services/ai_settings.dart';

class AiSettingsScreen extends StatefulWidget {
  const AiSettingsScreen({super.key, required this.store});

  final SettingsStore store;

  @override
  State<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends State<AiSettingsScreen> {
  AiProvider _provider = AiProvider.embedded;
  final _key = TextEditingController();
  final _model = TextEditingController();
  final _url = TextEditingController(text: AiSettings.defaults.ollamaUrl);
  final _projector = TextEditingController();
  bool _loading = true;
  bool _showKey = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    _url.dispose();
    _projector.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final s = await widget.store.load();
    if (!mounted) return;
    setState(() {
      _provider = s.provider;
      _key.text = s.apiKey;
      _model.text = s.model;
      _url.text = s.ollamaUrl;
      _projector.text = s.localProjectorPath;
      _loading = false;
    });
  }

  Future<void> _switchProvider(AiProvider p) async {
    final s = await widget.store.loadFor(p);
    if (!mounted) return;
    setState(() {
      _provider = p;
      _key.text = s.apiKey;
      _model.text = s.model;
      _projector.text = s.localProjectorPath;
    });
  }

  Future<void> _save() async {
    await widget.store.save(AiSettings(
      provider: _provider,
      apiKey: _key.text,
      model: _model.text,
      ollamaUrl: _url.text,
      localProjectorPath: _projector.text,
    ));
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.t('ai_settings'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                DropdownButtonFormField<AiProvider>(
                  value: _provider,
                  decoration: InputDecoration(labelText: AppStrings.t('supplier'), border: const OutlineInputBorder()),
                  items: [
                    for (final p in AiProvider.values)
                      DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: (p) {
                    if (p != null) _switchProvider(p);
                  },
                ),
                const SizedBox(height: 16),
                if (_provider.needsKey)
                  TextField(
                    controller: _key,
                    obscureText: !_showKey,
                    decoration: InputDecoration(
                      labelText: AppStrings.t('api_key'),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_showKey
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => setState(() => _showKey = !_showKey),
                      ),
                    ),
                  ),
                if (_provider == AiProvider.embedded) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _projector,
                    decoration: const InputDecoration(labelText: 'Projector multimodal (mmproj.gguf) — opțional pentru Vision', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['gguf']);
                      final path = result?.files.single.path;
                      if (path != null) setState(() => _model.text = path);
                    },
                    icon: const Icon(Icons.folder_open), label: const Text('Alege modelul local'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['gguf']);
                      final path = result?.files.single.path;
                      if (path != null) setState(() => _projector.text = path);
                    },
                    icon: const Icon(Icons.image_search), label: const Text('Alege projector Vision'),
                  ),
                  const SizedBox(height: 8),
                ],
                if (_provider == AiProvider.ollama)
                  TextField(
                    controller: _url,
                    decoration: InputDecoration(labelText: AppStrings.t('ollama_url'), border: const OutlineInputBorder()),
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: _model,
                  decoration: InputDecoration(
                    labelText: _provider == AiProvider.embedded ? 'Model GGUF local (cale fișier)' : '${AppStrings.t('model_name')} (${_provider.defaultModel})',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(AppStrings.t('ai_privacy_note')),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(AppStrings.t('save')),
                ),
              ],
            ),
    );
  }
}
