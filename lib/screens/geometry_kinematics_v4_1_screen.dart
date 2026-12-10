import 'package:flutter/material.dart';
import '../services/geometry_kinematics_v4_1.dart';

class GeometryKinematicsV41Screen extends StatefulWidget {
  const GeometryKinematicsV41Screen({super.key});
  @override
  State<GeometryKinematicsV41Screen> createState() => _GeometryKinematicsV41ScreenState();
}

class _GeometryKinematicsV41ScreenState extends State<GeometryKinematicsV41Screen> {
  final _service = GeometryKinematicsV41();
  Map<String, dynamic>? _result;
  String _format = 'DXF';

  void _runDemo() {
    final cad = _service.cadIntakeStatus(_format);
    final axes = _service.validateMoves(
      verifiedAxes: {'X', 'Z'},
      axisLimits: {'X': {'min': -200, 'max': 200}, 'Z': {'min': -500, 'max': 500}},
      moves: [{'X': 25, 'Z': -40}, {'Y': 5}],
    );
    setState(() => _result = {'cad_intake': cad, 'kinematics': axes});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('CAD & Kinematics v4.1')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Import CAD și verificare cinematică', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('DXF: subset 2D. STEP/STL: identificare și rutare către puntea CAD. Nicio geometrie necunoscută nu este completată automat.'),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: _format, items: const [
        DropdownMenuItem(value: 'DXF', child: Text('DXF')),
        DropdownMenuItem(value: 'STEP', child: Text('STEP / STP')),
        DropdownMenuItem(value: 'STL', child: Text('STL')),
      ], onChanged: (v) => setState(() => _format = v ?? 'DXF')),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _runDemo, icon: const Icon(Icons.fact_check), label: const Text('Rulează preflight demonstrativ')),
      if (_result != null) ...[
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CAD: ${_result!['cad_intake']['status']}'),
          const Divider(),
          Text('Cinematică: ${_result!['kinematics']['status']}'),
          for (final e in (_result!['kinematics']['blocking_errors'] as List)) Text('• $e'),
          for (final w in (_result!['kinematics']['warnings'] as List)) Text('• $w'),
          const SizedBox(height: 8),
          const Text('Simulare CNC: NEEXECUTATĂ · Generare NC: DEZACTIVATĂ', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
        ]))),
      ],
    ]),
  );
}
