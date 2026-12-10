import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';
import '../models/machine_profile.dart';
import '../services/catalog_repository.dart';
import '../services/controller_registry_service.dart';

class MachinesScreen extends StatefulWidget {
  const MachinesScreen({super.key});

  @override
  State<MachinesScreen> createState() => _MachinesScreenState();
}

class _MachinesScreenState extends State<MachinesScreen> {
  final TextEditingController _search = TextEditingController();
  late Future<List<Map<String, dynamic>>> _catalogFuture;

  bool get _en => AppLocaleController.instance.isEnglish;

  @override
  void initState() {
    super.initState();
    _catalogFuture = _loadCatalog();
  }

  Future<List<Map<String, dynamic>>> _loadCatalog() async {
    await CatalogRepository.instance.initialize();
    return CatalogRepository.instance.globalMachineCatalog();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(AppStrings.t('profile_cnc'), style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(AppStrings.t('custom_machine_notice')),
        const SizedBox(height: 18),
        Text(_en ? 'Project machine profiles' : 'Profiluri de utilaje ale proiectului', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final machine in MachineProfile.supported)
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.precision_manufacturing),
              title: Text(machine.name),
              subtitle: Text(machine.controller),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                _DetailRow(label: AppStrings.t('machine_type'), value: machine.machineType),
                _DetailRow(label: AppStrings.t('y_axis'), value: machine.hasYAxis ? AppStrings.t('yes') : AppStrings.t('no')),
                _DetailRow(label: AppStrings.t('live_tools'), value: machine.hasLiveTooling ? AppStrings.t('yes') : AppStrings.t('no')),
                _DetailRow(label: AppStrings.t('sub_spindle'), value: machine.hasSubSpindle ? AppStrings.t('yes') : AppStrings.t('no')),
                const SizedBox(height: 8),
                Text(_en ? AppStrings.t('profile_note') : machine.notes),
              ],
            ),
          ),
        const SizedBox(height: 20),
        Text(_en ? 'Global CNC discovery catalog' : 'Catalog global de identificare CNC', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(_en
            ? 'Manufacturer/model index. Catalog entries are discovery records, not verified machine configurations or postprocessor approvals.'
            : 'Index de producători și modele. Înregistrările sunt pentru identificare, nu reprezintă configurații fizice verificate sau aprobări de postprocesor.'),
        const SizedBox(height: 10),
        TextField(
          controller: _search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: _en ? 'Search manufacturer, model, controller...' : 'Caută producător, model, controler...',
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _catalogFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError) {
              return Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('${_en ? 'Catalog load error' : 'Eroare la încărcarea catalogului'}: ${snapshot.error}')));
            }
            final all = snapshot.data ?? const <Map<String, dynamic>>[];
            final q = _search.text.trim().toLowerCase();
            final rows = all.where((m) {
              final manufacturer = (m['manufacturer']?['name'] ?? '').toString();
              final family = (m['family']?['family_name'] ?? '').toString();
              final model = (m['model_name'] ?? '').toString();
              final variants = (m['variants'] as List? ?? const []).map((v) => '${v['variant_name']} ${v['controller']?['controller_family']} ${v['controller']?['controller_model']}').join(' ');
              return q.isEmpty || '$manufacturer $family $model $variants'.toLowerCase().contains(q);
            }).toList();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${rows.length} / ${all.length} ${_en ? 'models' : 'modele'}', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              for (final model in rows) _CatalogModelCard(model: model, english: _en),
            ]);
          },
        ),
        const SizedBox(height: 12),
        const _CatalogWarning(),
        const SizedBox(height: 22),
        _ControllerRegistrySection(english: _en),
      ],
    );
  }
}


class _ControllerRegistrySection extends StatefulWidget {
  const _ControllerRegistrySection({required this.english});
  final bool english;
  @override
  State<_ControllerRegistrySection> createState() => _ControllerRegistrySectionState();
}

class _ControllerRegistrySectionState extends State<_ControllerRegistrySection> {
  final TextEditingController _query = TextEditingController();
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() {
    super.initState();
    _future = ControllerRegistryService.instance.all();
  }
  @override
  void dispose() { _query.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final en = widget.english;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(en ? 'Controller generations & dialect registry' : 'Registru generații și dialecte controlere', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 6),
      Text(en
        ? 'Offline controller-family index with source status and machine-specific requirements.'
        : 'Index offline al familiilor de controlere, cu proveniența surselor și cerințe pentru identificarea mașinii exacte.'),
      const SizedBox(height: 10),
      TextField(controller: _query, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: en ? 'Search FANUC, SINUMERIK, MAZATROL...' : 'Caută FANUC, SINUMERIK, MAZATROL...', border: const OutlineInputBorder()), onChanged: (_) => setState(() { _future = ControllerRegistryService.instance.search(_query.text); })),
      const SizedBox(height: 8),
      FutureBuilder<List<Map<String, dynamic>>>(future: _future, builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()));
        if (snap.hasError) return Text('${en ? 'Registry error' : 'Eroare registru'}: ${snap.error}');
        final rows = snap.data ?? const <Map<String,dynamic>>[];
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${rows.length} ${en ? 'controller entries' : 'înregistrări controlere'}', style: Theme.of(context).textTheme.labelLarge),
          for (final c in rows) Card(child: ExpansionTile(
            leading: Icon(c['verification_status'] == 'accepted' ? Icons.verified_outlined : Icons.pending_outlined),
            title: Text('${c['manufacturer'] ?? 'Unknown'} · ${c['controller_model']}'),
            subtitle: Text('${c['controller_family']} · ${c['generation']} · ${c['verification_status']}'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              _DetailRow(label: en ? 'Technology scope' : 'Domeniu tehnologic', value: '${c['technology_scope']}'),
              _DetailRow(label: en ? 'Programming modes' : 'Limbaje programare', value: (c['programming_modes'] as List? ?? const []).join(', ')),
              _DetailRow(label: en ? 'Machine-builder dependency' : 'Dependență producător utilaj', value: '${c['machine_builder_dependency']}'),
              if ((c['axis_model_notes'] ?? '').toString().isNotEmpty) Text(c['axis_model_notes'].toString()),
              if ((c['cycle_model_notes'] ?? '').toString().isNotEmpty) Text(c['cycle_model_notes'].toString()),
              const Divider(),
              Text(en ? 'Required before a machine-specific post' : 'Obligatoriu înainte de un postprocesor specific mașinii', style: Theme.of(context).textTheme.titleSmall),
              for (final req in c['postprocessor_requirements'] as List? ?? const []) Padding(padding: const EdgeInsets.only(top: 5), child: Align(alignment: Alignment.centerLeft, child: Text('• ${req['key']}: ${req['description']}'))),
              const SizedBox(height: 8),
              Text(en ? 'This registry entry cannot authorize NC output.' : 'Această înregistrare nu poate autoriza emiterea NC.', style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600)),
            ],
          )),
        ]);
      }),
    ]);
  }
}

class _CatalogModelCard extends StatelessWidget {
  const _CatalogModelCard({required this.model, required this.english});
  final Map<String, dynamic> model;
  final bool english;

  @override
  Widget build(BuildContext context) {
    final manufacturer = model['manufacturer'] as Map? ?? const {};
    final family = model['family'] as Map? ?? const {};
    final variants = model['variants'] as List? ?? const [];
    final country = (manufacturer['country_code'] ?? '').toString();
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.precision_manufacturing_outlined),
        title: Text('${manufacturer['name'] ?? 'Unknown'} ${model['model_name'] ?? ''}'),
        subtitle: Text('${family['family_name'] ?? ''} · ${family['primary_technology'] ?? ''} · ${model['verification_status'] ?? 'unverified'}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _DetailRow(label: english ? 'Country' : 'Țară', value: country.isEmpty ? '—' : country),
          _DetailRow(label: english ? 'Generation' : 'Generație', value: (model['generation_label'] ?? 'Not established').toString()),
          _DetailRow(label: english ? 'Model years' : 'Ani model', value: '${model['model_year_from'] ?? 'unknown'} – ${model['model_year_to'] ?? 'unknown'}'),
          _DetailRow(label: english ? 'Variants in database' : 'Variante în bază', value: '${variants.length}'),
          if (model['official_model_url'] != null)
            SelectableText(model['official_model_url'].toString(), style: Theme.of(context).textTheme.bodySmall),
          for (final v in variants) ...[
            const Divider(),
            Text((v['variant_name'] ?? 'Variant').toString(), style: Theme.of(context).textTheme.titleSmall),
            _DetailRow(label: english ? 'Controller' : 'Controler', value: '${v['controller']?['controller_family'] ?? 'Unconfirmed'} ${v['controller']?['controller_model'] ?? ''}'),
            _DetailRow(label: english ? 'Axes' : 'Axe', value: (v['axes'] as List? ?? const []).map((a) => a['axis_name']).join(', ').isEmpty ? 'Not specified' : (v['axes'] as List).map((a) => a['axis_name']).join(', ')),
            _DetailRow(label: english ? 'Configuration' : 'Configurație', value: (v['configuration_status'] ?? 'unverified').toString()),
            _DetailRow(label: english ? 'Live tooling / sub-spindle' : 'Scule antrenate / subarbore', value: '${v['live_tooling'] ?? 'unknown'} / ${v['sub_spindle'] ?? 'unknown'}'),
            if ((v['notes'] ?? '').toString().isNotEmpty) Text(v['notes'].toString()),
          ],
        ],
      ),
    );
  }
}

class _CatalogWarning extends StatelessWidget {
  const _CatalogWarning();
  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Text(AppLocaleController.instance.isEnglish
          ? 'Safety gate: a catalog match does not authorize NC generation. Exact serial/options, control version, kinematics, tools, offsets and a validated postprocessor must be confirmed first.'
          : 'Poartă de siguranță: potrivirea din catalog nu autorizează generarea NC. Trebuie confirmate seria/opțiunile exacte, versiunea controlerului, cinematica, sculele, corecțiile și un postprocesor validat.'),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [SizedBox(width: 132, child: Text(label)), Expanded(child: Text(value))]),
  );
}
