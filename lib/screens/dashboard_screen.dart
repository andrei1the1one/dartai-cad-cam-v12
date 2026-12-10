import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';

import '../models/machine_profile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.projectCount,
    required this.onOpenProjects,
    required this.onOpenMachines,
  });

  final int projectCount;
  final VoidCallback onOpenProjects;
  final VoidCallback onOpenMachines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(AppStrings.t('welcome'), style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(AppStrings.t('dashboard_subtitle')),
        const SizedBox(height: 8),
        Text(
          AppStrings.t('workspace_description'),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _InfoCard(
              icon: Icons.folder_copy_outlined,
              title: AppStrings.t('saved_projects'),
              value: '$projectCount',
              onTap: onOpenProjects,
            ),
            _InfoCard(
              icon: Icons.precision_manufacturing_outlined,
              title: AppStrings.t('machine_profiles'),
              value: '${MachineProfile.supported.length}',
              onTap: onOpenMachines,
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(AppStrings.t('planned_modules'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        _ModuleTile(icon: Icons.view_in_ar_outlined, title: AppStrings.t('cad_import'), subtitle: 'DXF și verificare geometrică de bază; kernel CAD 3D complet în integrare.', status: 'Parțial'),
        _ModuleTile(icon: Icons.alt_route, title: AppStrings.t('cam_paths'), subtitle: 'Planificare tehnologică și generator de strunjire limitat; frezarea multi-axă este în dezvoltare.', status: 'Parțial'),
        _ModuleTile(icon: Icons.code, title: AppStrings.t('gcode_editor'), subtitle: 'Validare structurală și emitere preview pentru profilurile calificate limitat.', status: 'Preview'),
        _ModuleTile(icon: Icons.smart_toy_outlined, title: AppStrings.t('ai_assistant'), subtitle: 'OpenAI, Anthropic, Ollama și model GGUF local; rezultatele cer revizie inginerească.', status: 'Activ'),
        const SizedBox(height: 20),
        Card(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Padding(padding: const EdgeInsets.all(16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline), const SizedBox(width: 12), Expanded(child: Text(AppStrings.t('foundation_warning')))])),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 28),
                const SizedBox(height: 16),
                Text(value, style: Theme.of(context).textTheme.headlineMedium),
                Text(title),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Text(
          status,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }
}
