/// v4.1 conservative intake and kinematic preflight. Never emits NC.
class GeometryKinematicsV41 {
  static const schema = 'dartai.geometry_kinematics.v4_1';

  Map<String, dynamic> validateMoves({
    required Set<String> verifiedAxes,
    required Map<String, Map<String, double>> axisLimits,
    required List<Map<String, num>> moves,
  }) {
    const known = {'X', 'Y', 'Z', 'A', 'B', 'C'};
    final errors = <String>[];
    final warnings = <String>[];
    final finalPosition = <String, double>{};
    for (var i = 0; i < moves.length; i++) {
      for (final entry in moves[i].entries) {
        final axis = entry.key.toUpperCase();
        if (!known.contains(axis)) continue;
        if (!verifiedAxes.contains(axis)) {
          errors.add('Move ${i + 1}: axis $axis is not verified for this machine.');
          continue;
        }
        final value = entry.value.toDouble();
        final limits = axisLimits[axis];
        if (limits == null || !limits.containsKey('min') || !limits.containsKey('max')) {
          warnings.add('Axis $axis travel limits are missing.');
        } else if (value < limits['min']! || value > limits['max']!) {
          errors.add('Move ${i + 1}: $axis=$value is outside declared travel.');
        }
        finalPosition[axis] = value;
      }
    }
    return {
      'schema': schema,
      'status': errors.isEmpty ? 'review_required' : 'blocked',
      'final_position': finalPosition,
      'blocking_errors': errors,
      'warnings': warnings.toSet().toList(),
      'simulation_performed': false,
      'nc_generation_allowed': false,
      'production_release_allowed': false,
    };
  }

  Map<String, dynamic> cadIntakeStatus(String extension) {
    switch (extension.toLowerCase().replaceFirst('.', '')) {
      case 'dxf':
        return {'format': 'DXF', 'status': 'basic_entities_only_review_required'};
      case 'step':
      case 'stp':
        return {'format': 'STEP', 'status': 'cad_kernel_bridge_required'};
      case 'stl':
        return {'format': 'STL', 'status': 'mesh_kernel_bridge_required'};
      default:
        return {'format': extension, 'status': 'unsupported_format'};
    }
  }
}
