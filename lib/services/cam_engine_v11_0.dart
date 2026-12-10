import '../models/planar_profile.dart';
import 'cam_engine.dart';

/// CAM v11.0: inward offset preview for simple convex polygons.
/// This is geometric preview only; it is not a machine-qualified NC program.
class CamEngineV110 {
  const CamEngineV110();
  static const double _eps = 1e-8;

  CamResult convexContour({
    required PlanarProfile profile,
    required double topZ,
    required double depthMm,
    required CamTool tool,
  }) {
    final toolIssues = tool.validate();
    if (toolIssues.isNotEmpty) throw ArgumentError(toolIssues.join('\n'));
    final profileIssues = profile.validate();
    if (profileIssues.isNotEmpty) throw ArgumentError(profileIssues.join('\n'));
    if (!topZ.isFinite || !depthMm.isFinite || depthMm <= 0) {
      throw ArgumentError('Z superior și adâncimea trebuie să fie finite; adâncimea trebuie pozitivă.');
    }

    final points = profile.points;
    final orientation = profile.signedArea > 0 ? 1.0 : -1.0;
    var turnSign = 0;
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      final c = points[(i + 2) % points.length];
      final cross = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
      if (cross.abs() <= _eps) throw ArgumentError('Conturul convex nu poate conține vârfuri coliniare.');
      final sign = cross > 0 ? 1 : -1;
      if (turnSign == 0) turnSign = sign;
      if (turnSign != sign) throw ArgumentError('V11.0 acceptă momentan doar poligoane simple convexe; contur concav respins.');
    }

    final path = _inwardOffset(points, tool.diameterMm / 2, orientation);
    final offsetProfile = PlanarProfile(name: '${profile.name} — offset freză', points: path);
    final offsetIssues = offsetProfile.validate();
    if (offsetIssues.isNotEmpty || offsetProfile.signedArea.abs() <= _eps) {
      throw ArgumentError('Offset-ul interior se intersectează sau conturul este prea mic pentru această freză.');
    }
    for (var i = 0; i < points.length; i++) {
      final a = points[i], b = points[(i + 1) % points.length];
      final oa = path[i], ob = path[(i + 1) % path.length];
      if ((b.x - a.x) * (ob.x - oa.x) + (b.y - a.y) * (ob.y - oa.y) <= _eps) {
        throw ArgumentError('Offset interior inversat: freza este prea mare pentru acest contur.');
      }
    }
    // Reject a collapsed/inverted offset.
    if (offsetProfile.signedArea.sign != profile.signedArea.sign ||
        offsetProfile.signedArea.abs() >= profile.signedArea.abs()) {
      throw ArgumentError('Offset interior invalid: verifică diametrul frezei și dimensiunile profilului.');
    }

    final layers = (depthMm / tool.stepdownMm).ceil();
    final moves = <CamMove>[];
    for (var layer = 1; layer <= layers; layer++) {
      final z = topZ - depthMm * layer / layers;
      final first = path.first;
      moves.add(CamMove(x: first.x, y: first.y, z: topZ + 2, type: CamMoveType.rapid, pass: layer));
      moves.add(CamMove(x: first.x, y: first.y, z: z, type: CamMoveType.plunge, pass: layer));
      for (final p in path.skip(1)) {
        moves.add(CamMove(x: p.x, y: p.y, z: z, type: CamMoveType.feed, pass: layer));
      }
      moves.add(CamMove(x: first.x, y: first.y, z: z, type: CamMoveType.feed, pass: layer));
      moves.add(CamMove(x: first.x, y: first.y, z: topZ + 2, type: CamMoveType.rapid, pass: layer));
    }

    var cutLength = 0.0;
    CamMove? previous;
    for (final move in moves) {
      if (previous != null && move.type != CamMoveType.rapid) {
        final dx = move.x - previous.x;
        final dy = move.y - previous.y;
        final dz = move.z - previous.z;
        cutLength += _sqrt(dx * dx + dy * dy + dz * dz);
      }
      previous = move;
    }
    return CamResult(
      strategy: CamStrategy.contour2d,
      moves: List.unmodifiable(moves),
      warnings: const [
        'Offset geometric interior pentru poligoane convexe simple; contururile concave sunt respinse.',
        'Intrarea este plunge vertical; nu sunt implementate rampă, helix sau lead-in/lead-out.',
        'Nu sunt modelate raza reală a colțului, portscula, dispozitivele, cinematică ori coliziuni.',
        'Rezultatul este preview geometric, nu G-code validat pentru un controler CNC.',
      ],
      spindleRpm: CamEngine.spindleRpm(
        vcMMin: tool.vcMMin,
        diameterMm: tool.diameterMm,
        maxRpm: tool.maxRpm,
      ),
      estimatedCutLengthMm: cutLength,
      toolDiameterMm: tool.diameterMm,
    );
  }

  static List<Point2D> _inwardOffset(List<Point2D> points, double distance, double orientation) {
    final shiftedStarts = <Point2D>[];
    final directions = <Point2D>[];
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final length = _sqrt(dx * dx + dy * dy);
      if (length <= _eps) throw ArgumentError('Muchie cu lungime zero.');
      // For CCW polygons, the interior is to the left of each directed edge.
      final nx = -dy / length * orientation;
      final ny = dx / length * orientation;
      shiftedStarts.add(Point2D(a.x + nx * distance, a.y + ny * distance));
      directions.add(Point2D(dx, dy));
    }

    final result = <Point2D>[];
    for (var i = 0; i < points.length; i++) {
      final previous = (i - 1 + points.length) % points.length;
      final p = shiftedStarts[previous];
      final r = directions[previous];
      final q = shiftedStarts[i];
      final s = directions[i];
      final denominator = r.x * s.y - r.y * s.x;
      if (denominator.abs() <= _eps) throw ArgumentError('Offset imposibil: muchii paralele sau aproape paralele.');
      final qpx = q.x - p.x;
      final qpy = q.y - p.y;
      final t = (qpx * s.y - qpy * s.x) / denominator;
      final intersection = Point2D(p.x + t * r.x, p.y + t * r.y);
      if (!intersection.x.isFinite || !intersection.y.isFinite) {
        throw ArgumentError('Offset numeric invalid.');
      }
      result.add(intersection);
    }
    return List.unmodifiable(result);
  }

  static double _sqrt(double value) {
    if (value <= 0) return 0;
    double x = value > 1 ? value : 1.0;
    for (var i = 0; i < 24; i++) {
      x = (x + value / x) / 2;
    }
    return x;
  }
}
