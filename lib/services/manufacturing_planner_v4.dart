import 'dart:convert';

/// Deterministic v4 planner boundary. It proposes operations, never NC code.
class ManufacturingPlannerV4 {
  static const schema = 'dartai.manufacturing_plan.v4';
  static const _rules = <String, Map<String, String>>{
    'turned_od': {'operation': 'facing_and_turning', 'technology': 'turning', 'tool': 'Turning insert matched to geometry'},
    'turned_id': {'operation': 'boring_review', 'technology': 'turning', 'tool': 'Boring bar matched to bore geometry'},
    'external_thread': {'operation': 'threading', 'technology': 'turning', 'tool': 'Threading insert matched to pitch'},
    'internal_thread': {'operation': 'internal_threading', 'technology': 'turning', 'tool': 'Internal threading tool matched to pitch'},
    'groove': {'operation': 'grooving', 'technology': 'turning', 'tool': 'Grooving insert matched to width/depth'},
    'milled_pocket': {'operation': 'pocket_milling', 'technology': 'milling', 'tool': 'End mill matched to geometry'},
    'drilled_hole': {'operation': 'drilling', 'technology': 'drilling', 'tool': 'Drill matched to diameter/depth'},
    'contour_2d': {'operation': 'contour_milling', 'technology': 'milling', 'tool': 'End mill matched to contour'},
    'laser_profile': {'operation': 'profile_cutting', 'technology': 'laser', 'tool': 'OEM-approved laser process'},
    'wire_edm_profile': {'operation': 'wire_cutting', 'technology': 'wire_edm', 'tool': 'Qualified wire and OEM process'},
    'additive_geometry': {'operation': 'layer_build', 'technology': 'additive', 'tool': 'Qualified additive material/process'},
  };

  Map<String, dynamic> plan(Map<String, dynamic> job) {
    final missing = <String>[];
    final errors = <String>[];
    final warnings = <String>[];
    final operations = <Map<String, dynamic>>[];
    final material = Map<String, dynamic>.from(job['material'] as Map? ?? {});
    final machine = Map<String, dynamic>.from(job['machine'] as Map? ?? {});
    final tools = (job['tools'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final features = (job['features'] as List? ?? const []);
    if ((material['id'] ?? '').toString().isEmpty) missing.add('material.id');
    if (material['grade_confirmed'] != true) missing.add('material.grade_confirmed');
    if ((machine['id'] ?? '').toString().isEmpty) missing.add('machine.id');
    if ((machine['controller'] ?? '').toString().isEmpty) missing.add('machine.controller');
    if (machine['configuration_confirmed'] != true) missing.add('machine.configuration_confirmed');
    if (features.isEmpty) missing.add('features');
    final supported = (machine['supported_processes'] as List? ?? const []).map((e) => e.toString()).toSet();
    final verifiedAxes = (machine['verified_axes'] as List? ?? const []).map((e) => e.toString()).toSet();
    for (final axis in (machine['requested_axes'] as List? ?? const [])) {
      if (!verifiedAxes.contains(axis.toString())) errors.add('Axa $axis nu este confirmată în profilul exact al utilajului.');
    }
    for (var i = 0; i < features.length; i++) {
      final feature = features[i];
      if (feature is! Map || !_rules.containsKey(feature['type'])) {
        errors.add('Caracteristică necunoscută sau invalidă la poziția ${i + 1}.');
        continue;
      }
      final rule = _rules[feature['type']]!;
      final technology = rule['technology']!;
      final candidates = tools.where((t) => t['process'] == technology).toList();
      final verified = candidates.where((t) => t['verified'] == true && t['machine_id'] == machine['id']).toList();
      var status = 'tool_missing';
      var toolId = 'none';
      if (!supported.contains(technology)) {
        status = 'blocked_machine_capability';
        errors.add('Utilajul nu declară tehnologia $technology pentru ${feature['type']}.');
      } else if (verified.isNotEmpty) {
        status = 'candidate_tool_verified_for_machine';
        toolId = '${verified.first['id']}';
      } else if (candidates.isNotEmpty) {
        status = 'tool_candidate_requires_engineer_verification';
        toolId = '${candidates.first['id']}';
        warnings.add('Scula $toolId necesită verificare pentru utilaj.');
      } else {
        missing.add('tool_for:${feature['type']}');
      }
      operations.add({'sequence': operations.length + 1, 'feature_id': feature['id'] ?? 'feature_${i + 1}',
        'operation': rule['operation'], 'technology': technology, 'tool_requirement': rule['tool'],
        'tool_match': toolId, 'status': status});
    }
    if (material['datasheet_verified'] != true) warnings.add('Fișa tehnică a materialului nu este verificată; fără parametri de așchiere.');
    if (machine['oem_evidence_attached'] != true) warnings.add('Lipsesc dovezile OEM pentru configurația exactă.');
    if (job['drawing_approved'] != true) missing.add('drawing_approved');
    if (job['workholding_confirmed'] != true) missing.add('workholding_confirmed');
    final uniqueMissing = missing.toSet().toList()..sort();
    final blocked = errors.isNotEmpty || uniqueMissing.isNotEmpty;
    return {'schema': schema, 'status': blocked ? 'blocked_pending_inputs' : 'engineering_review_required',
      'operations': operations, 'missing_inputs': uniqueMissing, 'blocking_errors': errors,
      'warnings': warnings.toSet().toList(), 'process_parameters': null,
      'nc_generation_allowed': false, 'production_release_allowed': false,
      'decision': 'human_engineering_review_required'};
  }

  String encode(Map<String, dynamic> job) => const JsonEncoder.withIndent('  ').convert(plan(job));
}
