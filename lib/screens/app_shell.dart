import 'package:flutter/material.dart';

import '../i18n/app_locale.dart';
import '../models/cnc_project.dart';
import '../models/machine_profile.dart';
import '../services/project_repository.dart';
import 'autonomous_ai_screen.dart';
import 'dashboard_screen.dart';
import 'generator_screen.dart';
import 'machines_screen.dart';
import 'manufacturing_setup_screen.dart';
import 'projects_screen.dart';
import 'settings_screen.dart';
import 'cam_workspace_screen.dart';
import 'nc_program_screen.dart';
import 'manufacturing_planner_v4_screen.dart';
import 'geometry_kinematics_v4_1_screen.dart';
import 'ai_workbench_v12_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ProjectRepository _repository = ProjectRepository();
  int _selectedIndex = 0;
  List<CncProject> _projects = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final projects = await _repository.loadProjects();
      if (!mounted) return;
      setState(() {
        _projects = projects;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _createProject(String name, String machineId) async {
    final now = DateTime.now();
    final project = CncProject(
      id: now.microsecondsSinceEpoch.toString(),
      name: name,
      machineId: machineId,
      createdAt: now,
      updatedAt: now,
    );
    final updated = [project, ..._projects];
    await _repository.saveProjects(updated);
    if (!mounted) return;
    setState(() => _projects = updated);
  }

  Future<void> _deleteProject(String id) async {
    final updated = _projects.where((project) => project.id != id).toList();
    await _repository.saveProjects(updated);
    if (!mounted) return;
    setState(() => _projects = updated);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        projectCount: _projects.length,
        onOpenProjects: () => setState(() => _selectedIndex = 2),
        onOpenMachines: () => setState(() => _selectedIndex = 1),
      ),
      const MachinesScreen(),
      ProjectsScreen(
        projects: _projects,
        loading: _loading,
        error: _error,
        onCreate: _createProject,
        onDelete: _deleteProject,
        onRetry: _loadProjects,
      ),
      SettingsScreen(repository: _repository),
      const GeneratorScreen(),
      const AutonomousAiScreen(),
      const ManufacturingSetupScreen(),
      const NcProgramScreen(),
      const ManufacturingPlannerV4Screen(),
      const GeometryKinematicsV41Screen(),
    ];

    final destinations = [
      NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: AppStrings.t('home'),
      ),
      NavigationDestination(
        icon: Icon(Icons.precision_manufacturing_outlined),
        selectedIcon: Icon(Icons.precision_manufacturing),
        label: AppStrings.t('machines'),
      ),
      NavigationDestination(
        icon: Icon(Icons.folder_open_outlined),
        selectedIcon: Icon(Icons.folder),
        label: AppStrings.t('projects'),
      ),
      NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: AppStrings.t('settings'),
      ),
      NavigationDestination(
        icon: Icon(Icons.memory_outlined),
        selectedIcon: Icon(Icons.memory),
        label: AppStrings.t('generator'),
      ),
      NavigationDestination(
        icon: Icon(Icons.auto_awesome_outlined),
        selectedIcon: Icon(Icons.auto_awesome),
        label: AppStrings.t('autonomous'),
      ),
      NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2),
        label: AppStrings.t('manufacturing'),
      ),
      const NavigationDestination(icon: Icon(Icons.terminal), selectedIcon: Icon(Icons.code), label: 'NC v3.2'),
      const NavigationDestination(icon: Icon(Icons.account_tree_outlined), selectedIcon: Icon(Icons.account_tree), label: 'AI Plan v4'),
      const NavigationDestination(icon: Icon(Icons.view_in_ar_outlined), selectedIcon: Icon(Icons.view_in_ar), label: 'CAD/Kinematics'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppStrings.t('app')),
            actions: [
              IconButton(tooltip: 'DartAi AI Copilot v12', icon: const Icon(Icons.psychology_alt), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiWorkbenchV12Screen()))),
              IconButton(tooltip: AppStrings.t('cam_engine'), icon: const Icon(Icons.route), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CamWorkspaceScreen()))),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    'v12.0.0 Android',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: Text(AppStrings.t('home')),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.precision_manufacturing_outlined),
                      selectedIcon: Icon(Icons.precision_manufacturing),
                      label: Text(AppStrings.t('machines')),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.folder_open_outlined),
                      selectedIcon: Icon(Icons.folder),
                      label: Text(AppStrings.t('projects')),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: Text(AppStrings.t('settings')),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.memory_outlined),
                      selectedIcon: Icon(Icons.memory),
                      label: Text(AppStrings.t('generator')),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.auto_awesome_outlined),
                      selectedIcon: Icon(Icons.auto_awesome),
                      label: Text(AppStrings.t('autonomous')),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: Text(AppStrings.t('manufacturing')),
                    ),
                    const NavigationRailDestination(icon: Icon(Icons.terminal), selectedIcon: Icon(Icons.code), label: Text('NC v3.2')),
                    const NavigationRailDestination(icon: Icon(Icons.account_tree_outlined), selectedIcon: Icon(Icons.account_tree), label: Text('AI Plan v4')),
                    const NavigationRailDestination(icon: Icon(Icons.view_in_ar_outlined), selectedIcon: Icon(Icons.view_in_ar), label: Text('CAD/Kinematics')),
                  ],
                ),
              if (wide) const VerticalDivider(width: 1),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: pages,
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: destinations,
                ),
        );
      },
    );
  }
}
