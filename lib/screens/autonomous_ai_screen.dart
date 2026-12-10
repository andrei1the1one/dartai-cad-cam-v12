import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';
import 'package:flutter/services.dart';

import '../models/machine_profile.dart';
import '../services/ai_settings.dart';
import '../services/autonomous_cam_orchestrator.dart';
import '../services/drawing_extractor.dart';

class AutonomousAiScreen extends StatefulWidget {
  const AutonomousAiScreen({super.key});

  @override
  State<AutonomousAiScreen> createState() => _AutonomousAiScreenState();
}

class _AutonomousAiScreenState extends State<AutonomousAiScreen> {
  final _settingsStore = SettingsStore();
  MachineProfile _machine = MachineProfile.supported.first;
  String? _fileName;
  ExtractionResult? _extraction;
  Map<String, dynamic>? _plan;
  bool _busy = false;
  String? _error;

  Future<void> _runWorkflow() async {
    setState(() { _busy = true; _error = null; _plan = null; });
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'],
        withData: true,
      );
      if (picked == null || picked.files.single.bytes == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final file = picked.files.single;
      final ext = (file.extension ?? '').toLowerCase();
      final mime = ext == 'png' ? 'image/png' : ext == 'webp' ? 'image/webp' : 'image/jpeg';
      final settings = await _settingsStore.load();
      final extracted = await DrawingExtractor(settings).extract(bytes: file.bytes!, mimeType: mime);
      if (!mounted) return;
      setState(() { _fileName = file.name; _extraction = extracted; });
      final machine = _machine;
      final plan = await AutonomousCamOrchestrator(settings).createPlan(
        drawing: extracted,
        machineName: machine.name,
        controller: machine.controller,
        hasYAxis: machine.hasYAxis,
        hasLiveTooling: machine.hasLiveTooling,
        hasSubSpindle: machine.hasSubSpindle,
      );
      if (!mounted) return;
      setState(() => _plan = plan);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('${AppStrings.t('autonomous')} CAM', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(AppStrings.t('dashboard_subtitle')),
        const SizedBox(height: 18),
        DropdownButtonFormField<MachineProfile>(
          value: _machine,
          decoration: InputDecoration(labelText: AppStrings.t('machine'), border: const OutlineInputBorder()),
          items: MachineProfile.supported.map((m) => DropdownMenuItem(value: m, child: Text('${m.name} · ${m.controller}'))).toList(),
          onChanged: _busy ? null : (m) { if (m != null) setState(() => _machine = m); },
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _runWorkflow,
          icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
          label: Text(_busy ? AppStrings.t('ai_analyzing') : AppStrings.t('ai_flow_start')),
        ),
        if (_fileName != null) ...[
          const SizedBox(height: 8),
          ListTile(leading: const Icon(Icons.image_outlined), title: Text(_fileName!), subtitle: Text(AppStrings.t('drawing_analyzed'))),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Card(color: Theme.of(context).colorScheme.errorContainer, child: Padding(padding: const EdgeInsets.all(12), child: Text(_error!))),
        ],
        if (_extraction != null) ...[
          const SizedBox(height: 12),
          Text(AppStrings.t('extracted_data'), style: TextStyle(fontWeight: FontWeight.bold)),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('${AppStrings.t('part_name')}: ${_extraction!.name ?? '—'}\n${AppStrings.t('material')}: ${_extraction!.material ?? '—'}\n${AppStrings.t('stock_diameter')}: ${_extraction!.stockDiameter ?? '—'} mm\n${AppStrings.t('part_length')}: ${_extraction!.totalLength ?? '—'} mm\nProfile points: ${_extraction!.profile.length}\nUnreadable notes: ${_extraction!.unreadable.length}'))),
        ],
        if (_plan != null) ...[
          const SizedBox(height: 12),
          Row(children: [Expanded(child: Text(AppStrings.t('ai_technical_plan'), style: TextStyle(fontWeight: FontWeight.bold))), IconButton(tooltip: AppStrings.t('copy_json'), onPressed: () => Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(_plan!))), icon: const Icon(Icons.copy))]),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: SelectableText(const JsonEncoder.withIndent('  ').convert(_plan!)))),
          Card(child: ListTile(leading: const Icon(Icons.warning_amber), title: Text(AppStrings.t('approve_required')), subtitle: Text(AppStrings.t('ai_approval_warning')))),
        ],
        const SizedBox(height: 16),
        Text(AppStrings.t('ai_provider'), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
