import 'package:flutter/material.dart';
import '../services/manufacturing_planner_v4.dart';

class ManufacturingPlannerV4Screen extends StatefulWidget {
  const ManufacturingPlannerV4Screen({super.key});
  @override
  State<ManufacturingPlannerV4Screen> createState() => _ManufacturingPlannerV4ScreenState();
}

class _ManufacturingPlannerV4ScreenState extends State<ManufacturingPlannerV4Screen> {
  final _planner = ManufacturingPlannerV4();
  Map<String, dynamic>? _result;

  void _runDemo() {
    final job = <String, dynamic>{
      'job_id': 'DEMO-TURN-001', 'drawing_approved': false, 'workholding_confirmed': false,
      'material': {'id': 'aisi4140', 'grade_confirmed': false, 'datasheet_verified': false},
      'machine': {'id': 'haas_ds30y', 'controller': 'Haas NGC', 'configuration_confirmed': false,
        'oem_evidence_attached': false, 'supported_processes': ['turning'],
        'verified_axes': ['X', 'Z'], 'requested_axes': ['X', 'Y', 'Z']},
      'features': [{'id': 'OD-01', 'type': 'turned_od'}, {'id': 'THREAD-01', 'type': 'external_thread'}],
      'tools': [],
    };
    setState(() => _result = _planner.plan(job));
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('AI Manufacturing Planner v4.0')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Planificare tehnologică explicabilă', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Transformă caracteristicile piesei în operații candidate. Rezultatul necesită verificare inginerească și nu generează cod NC.'),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _runDemo, icon: const Icon(Icons.play_arrow), label: const Text('Rulează analiza demonstrativă')),
        if (result != null) ...[
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Status: ${result['status']}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Operații candidate: ${(result['operations'] as List).length}'),
            Text('Date lipsă: ${(result['missing_inputs'] as List).length}'),
            Text('Erori blocante: ${(result['blocking_errors'] as List).length}'),
            const Divider(),
            const Text('Operații', style: TextStyle(fontWeight: FontWeight.bold)),
            for (final op in (result['operations'] as List).cast<Map<String, dynamic>>())
              ListTile(contentPadding: EdgeInsets.zero, title: Text('${op['sequence']}. ${op['operation']}'), subtitle: Text('${op['feature_id']} · ${op['technology']} · ${op['status']}')),
            const Divider(),
            const Text('Date lipsă / erori', style: TextStyle(fontWeight: FontWeight.bold)),
            for (final item in [...(result['missing_inputs'] as List), ...(result['blocking_errors'] as List)])
              Text('• $item'),
            const SizedBox(height: 12),
            const Text('NC generation: DISABLED', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            const Text('Eliberare producție: DISABLED', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
          ]))),
        ],
      ]),
    );
  }
}
