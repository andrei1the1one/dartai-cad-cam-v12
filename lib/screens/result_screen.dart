import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';

import '../services/toolpath.dart';
import '../services/gcode_validator.dart';
import '../widgets/toolpath_painter.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.machineName,
    required this.programNumber,
    required this.code,
    required this.warnings,
  });

  final String machineName;
  final String programNumber;
  final String code;
  final List<String> warnings;

  Future<void> _save(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: AppStrings.t('save_nc'),
        fileName: 'O$programNumber.nc',
        type: FileType.custom,
        allowedExtensions: const ['nc', 'txt', 'tap'],
      );
      if (path == null) return;
      await File(path).writeAsString(code);
      messenger.showSnackBar(SnackBar(content: Text('${AppStrings.t('saved_path')}: $path')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('${AppStrings.t('save_error')}: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final segments = parseToolpath(code);
    final validation = GcodeValidator().validate(code);
    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStrings.t('program')} – $machineName'),
        actions: [
          IconButton(
            tooltip: AppStrings.t('save_nc'),
            icon: const Icon(Icons.save),
            onPressed: () => _save(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        validation.hasErrors ? Icons.error : Icons.fact_check,
                        color: validation.hasErrors
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${AppStrings.t('static_check')}: ${validation.errors} ${AppStrings.t('errors')}, ${validation.warnings} ${AppStrings.t('warnings')}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(AppStrings.t('static_scope')),
                  for (final issue in validation.issues)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${AppStrings.t('line')} ${issue.line} · ${issue.level.name.toUpperCase()} · ${issue.message}',
                      ),
                    ),
                ],
              ),
            ),
          ),
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in warnings)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('• $w'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomPaint(
                size: Size.infinite,
                painter: ToolpathPainter(segments),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(width: 12, height: 12, color: Colors.redAccent),
              const SizedBox(width: 8),
              Text(AppStrings.t('rapid')),
              const SizedBox(width: 24),
              Container(width: 12, height: 12, color: Colors.greenAccent),
              const SizedBox(width: 8),
              Text(AppStrings.t('feed')),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16181F),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              code,
              style: const TextStyle(
                fontFamily: 'Consolas',
                fontFamilyFallback: ['monospace'],
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _save(context),
        icon: const Icon(Icons.download),
        label: Text(AppStrings.t('export_nc_label')),
      ),
    );
  }
}
