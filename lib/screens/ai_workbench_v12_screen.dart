import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/machine_profile.dart';
import '../services/ai_settings.dart';
import 'ai_settings_screen.dart';
import '../services/ai_workbench_v12.dart';

class AiWorkbenchV12Screen extends StatefulWidget {
  const AiWorkbenchV12Screen({super.key});

  @override
  State<AiWorkbenchV12Screen> createState() => _AiWorkbenchV12ScreenState();
}

class _AiWorkbenchV12ScreenState extends State<AiWorkbenchV12Screen> {
  final _settingsStore = SettingsStore();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, String>> _history = [];
  AiSettings? _settings;
  MachineProfile _machine = MachineProfile.supported.first;
  bool _busy = false;
  String? _error;
  String? _diagnostic;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsStore.load();
    if (!mounted) return;
    setState(() => _settings = settings);
    _checkProvider();
  }

  Future<void> _checkProvider() async {
    final settings = _settings;
    if (settings == null) return;
    try {
      final result = await AiWorkbenchV12(settings).diagnose();
      if (mounted) setState(() => _diagnostic = result);
    } catch (e) {
      if (mounted) setState(() => _diagnostic = 'Verificare eșuată: $e');
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final settings = _settings;
    if (text.isEmpty || settings == null || _busy) return;
    _input.clear();
    setState(() {
      _busy = true;
      _error = null;
      _history.add({'role': 'user', 'content': text});
    });
    try {
      final prior = _history.length > 1 ? _history.sublist(0, _history.length - 1) : <Map<String, String>>[];
      final machineContext = 'Context utilaj selectat: ${_machine.name}; controler: ${_machine.controller}; tip: ${_machine.machineType}; axa Y: ${_machine.hasYAxis}; scule antrenate: ${_machine.hasLiveTooling}; subarbore: ${_machine.hasSubSpindle}; note: ${_machine.notes}. Întrebarea operatorului: $text';
      final answer = await AiWorkbenchV12(settings).reply(prompt: machineContext, history: prior);
      if (!mounted) return;
      setState(() => _history.add({'role': 'assistant', 'content': answer}));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AiSettingsScreen(store: _settingsStore),
    ));
    await _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(children: [
            const Icon(Icons.psychology_alt, size: 28),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DartAi Industrial Copilot v12', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text(_settings?.provider.label ?? 'Se încarcă setările AI…', style: theme.textTheme.bodySmall),
            ])),
            IconButton(tooltip: 'Setări AI', onPressed: _openSettings, icon: const Icon(Icons.tune)),
            IconButton(tooltip: 'Verifică AI', onPressed: _checkProvider, icon: const Icon(Icons.wifi_tethering)),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: DropdownButtonFormField<MachineProfile>(
          value: _machine, isExpanded: true, decoration: const InputDecoration(labelText: 'Context utilaj', border: OutlineInputBorder(), isDense: true),
          items: MachineProfile.supported.map((m) => DropdownMenuItem(value: m, child: Text('${m.name} · ${m.controller}'))).toList(),
          onChanged: (m) { if (m != null) setState(() => _machine = m); },
        )),
        if (_diagnostic != null)
          Container(width: double.infinity, margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(10), decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
            child: Text(_diagnostic!, style: theme.textTheme.bodySmall)),
        Expanded(child: _history.isEmpty
            ? _welcome(theme)
            : ListView.builder(controller: _scroll, padding: const EdgeInsets.all(16),
                itemCount: _history.length, itemBuilder: (context, index) => _message(_history[index], theme))),
        if (_error != null)
          Container(width: double.infinity, margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(10), color: theme.colorScheme.errorContainer,
            child: Text(_error!)),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        SafeArea(top: false, child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: TextField(controller: _input, minLines: 1, maxLines: 5,
              textInputAction: TextInputAction.send, onSubmitted: (_) => _send(),
              decoration: const InputDecoration(hintText: 'Întreabă despre CNC, CAM, scule, postprocesoare…', border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: _busy || _settings == null ? null : _send,
              icon: const Icon(Icons.send), tooltip: 'Trimite'),
          ]),
        )),
        Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(
          'AI consultativ · Nu transmite cod direct către utilaj · Verificarea operatorului este obligatorie',
          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error), textAlign: TextAlign.center)),
      ],
    );
  }

  Widget _welcome(ThemeData theme) => Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.precision_manufacturing, size: 54, color: theme.colorScheme.primary),
      const SizedBox(height: 12),
      Text('Copilot tehnologic CNC', style: theme.textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text('Analizează procese, explică alarme, compară strategii CAM și identifică informațiile lipsă. AI-ul nu înlocuiește postprocesorul, simularea sau aprobarea operatorului.', textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
        _suggestion('Analizează un proces de strunjire'),
        _suggestion('Ce verific la un Haas DS-30Y?'),
        _suggestion('Compară frezarea climb și conventional'),
        _suggestion('Ajută-mă să verific un postprocesor'),
      ]),
    ])));

  Widget _suggestion(String text) => ActionChip(label: Text(text), onPressed: () { _input.text = text; _send(); });

  Widget _message(Map<String, String> item, ThemeData theme) {
    final user = item['role'] == 'user';
    return Align(alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(constraints: const BoxConstraints(maxWidth: 720), margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12), decoration: BoxDecoration(
          color: user ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(user ? 'TU' : 'DARTAI AI', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          SelectableText(item['content'] ?? ''),
          if (!user) Align(alignment: Alignment.centerRight, child: IconButton(
            visualDensity: VisualDensity.compact, tooltip: 'Copiază răspunsul',
            onPressed: () => Clipboard.setData(ClipboardData(text: item['content'] ?? '')),
            icon: const Icon(Icons.copy, size: 16))),
        ])));
  }
}

