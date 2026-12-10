import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';

import '../models/cnc_project.dart';
import '../models/machine_profile.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({
    super.key,
    required this.projects,
    required this.loading,
    required this.error,
    required this.onCreate,
    required this.onDelete,
    required this.onRetry,
  });

  final List<CncProject> projects;
  final bool loading;
  final String? error;
  final Future<void> Function(String name, String machineId) onCreate;
  final Future<void> Function(String id) onDelete;
  final VoidCallback onRetry;

  Future<void> _showCreateDialog(BuildContext context) async {
    final nameController = TextEditingController();
    String machineId = MachineProfile.supported.first.idValue;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppStrings.t('new_project')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: InputDecoration(labelText: AppStrings.t('project_name'), hintText: AppStrings.t('project_example')),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: machineId,
                decoration: InputDecoration(labelText: AppStrings.t('machine')),
                items: MachineProfile.supported
                    .map(
                      (machine) => DropdownMenuItem(
                        value: machine.idValue,
                        child: Text(machine.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => machineId = value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppStrings.t('cancel')),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(AppStrings.t('create')),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      await onCreate(nameController.text.trim(), machineId);
    }
    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.t('projects_title'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showCreateDialog(context),
              icon: const Icon(Icons.add),
              label: Text(AppStrings.t('new_project')),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (loading) const LinearProgressIndicator(),
        if (error != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(AppStrings.t('catalog_error')),
              subtitle: Text(error!),
              trailing: IconButton(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
              ),
            ),
          ),
        if (!loading && error == null && projects.isEmpty)
          Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Icon(Icons.folder_open, size: 42), const SizedBox(height: 12), Text(AppStrings.t('empty_projects')), Text(AppStrings.t('start_new_project'))]))),
        for (final project in projects)
          Card(
            child: ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(project.name),
              subtitle: Text(
                '${MachineProfile.fromId(project.machineId)?.name ?? project.machineId}'
                '\n${AppStrings.t('project_updated')}: ${_formatDate(project.updatedAt)}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: AppStrings.t('delete'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, project),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CncProject project,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.t('delete_project_question')),
        content: Text('${project.name} ${AppStrings.t('project_deleted_local')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) await onDelete(project.id);
  }

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}
