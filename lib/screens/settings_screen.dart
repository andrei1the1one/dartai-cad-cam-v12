import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';

import '../services/project_repository.dart';
import '../services/ai_settings.dart';
import 'ai_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.repository});

  final ProjectRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(AppStrings.t('settings'), style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppStrings.t('language'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: AppLocaleController.instance.languageCode,
                items: [DropdownMenuItem(value: 'ro', child: Text(AppStrings.t('romanian'))), DropdownMenuItem(value: 'en', child: Text(AppStrings.t('english')))],
                onChanged: (value) { if (value != null) AppLocaleController.instance.setLanguage(value); },
              ),
            ]),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.key_outlined),
            title: Text(AppStrings.t('ai_setup')),
            subtitle: Text(AppStrings.t('ai_provider_subtitle')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => AiSettingsScreen(store: SettingsStore()),
            )),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: Text(AppStrings.t('local_storage')),
            subtitle: Text(AppStrings.t('storage_subtitle')),
            onTap: () async {
              final path = await repository.getStoragePath();
              if (!context.mounted) return;
              await showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(AppStrings.t('data_location')),
                  content: SelectableText(path),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppStrings.t('close')),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Card(child: ListTile(leading: const Icon(Icons.info_outline), title: const Text('DartAi CaD/CaM'), subtitle: const Text('Version 2.0.0 · Industrial Multi-CNC Foundation'))),
        Padding(padding: const EdgeInsets.only(top: 12), child: Text(AppStrings.t('ai_approval_warning'))),
      ],
    );
  }
}
