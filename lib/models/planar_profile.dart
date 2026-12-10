/// Geometrie 2D în milimetri, în planul XY.
class Point2D {
  const Point2D(this.x, this.y);
  final double x;
  final double y;
}

/// Contur poligonal închis implicit (ultimul punct se unește cu primul).
/// Nu se acceptă arce în această versiune.
class PlanarProfile {
  const PlanarProfile({required this.name, required this.points, this.thickness = 0});
  final String name;
  final List<Point2D> points;
  /// Grosime pentru modelul 3D prin extrudare; 0 înseamnă doar geometrie 2D.
  final double thickness;

  List<String> validate() {
    const eps = 1e-8;
    final issues = <String>[];
    if (points.length < 3) issues.add('Conturul are nevoie de minimum 3 puncte.');
    if (!thickness.isFinite || thickness < 0) {
      issues.add('Grosimea trebuie să fie finită și nenegativă.');
    }
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      if (!p.x.isFinite || !p.y.isFinite) {
        issues.add('Punctul ${i + 1} are coordonate nenumerice.');
      }
      if (i > 0 && (p.x - points[i - 1].x).abs() <= eps &&
          (p.y - points[i - 1].y).abs() <= eps) {
        issues.add('Puncte consecutive duplicate la poziția ${i + 1}.');
      }
    }
    if (points.length >= 3 && points.every((p) => p.x.isFinite && p.y.isFinite)) {
      if (signedArea.abs() <= eps) issues.add('Conturul are arie nulă sau este coliniar.');
      for (var i = 0; i < points.length; i++) {
        final a = points[i];
        final b = points[(i + 1) % points.length];
        if ((a.x - b.x).abs() <= eps && (a.y - b.y).abs() <= eps) {
          issues.add('Segment de lungime zero la muchia ${i + 1}.');
        }
      }
      // Verificare O(n²) pentru autointersecții între muchii neadiacente.
      for (var i = 0; i < points.length; i++) {
        final i2 = (i + 1) % points.length;
        for (var j = i + 1; j < points.length; j++) {
          final j2 = (j + 1) % points.length;
          if (i == j || i2 == j || j2 == i) continue;
          if (_intersects(points[i], points[i2], points[j], points[j2], eps)) {
            issues.add('Conturul se autointersectează între muchiile ${i + 1} și ${j + 1}.');
          }
        }
      }
    }
    return List.unmodifiable(issues);
  }

  double get signedArea {
    if (points.length < 3) return 0;
    var sum = 0.0;
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      sum += a.x * b.y - b.x * a.y;
    }
    return sum / 2;
  }

  static double _cross(Point2D a, Point2D b, Point2D c) =>
      (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);

  static bool _onSegment(Point2D a, Point2D b, Point2D p, double eps) =>
      p.x >= (a.x < b.x ? a.x : b.x) - eps &&
      p.x <= (a.x > b.x ? a.x : b.x) + eps &&
      p.y >= (a.y < b.y ? a.y : b.y) - eps &&
      p.y <= (a.y > b.y ? a.y : b.y) + eps;

  static bool _intersects(Point2D a, Point2D b, Point2D c, Point2D d, double eps) {
    final o1 = _cross(a, b, c);
    final o2 = _cross(a, b, d);
    final o3 = _cross(c, d, a);
    final o4 = _cross(c, d, b);
    if (((o1 > eps && o2 < -eps) || (o1 < -eps && o2 > eps)) &&
        ((o3 > eps && o4 < -eps) || (o3 < -eps && o4 > eps))) return true;
    if (o1.abs() <= eps && _onSegment(a, b, c, eps)) return true;
    if (o2.abs() <= eps && _onSegment(a, b, d, eps)) return true;
    if (o3.abs() <= eps && _onSegment(c, d, a, eps)) return true;
    if (o4.abs() <= eps && _onSegment(c, d, b, eps)) return true;
    return false;
  }
}
