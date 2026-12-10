/// Segment de traiectorie pentru previzualizare (X = diametru, Z = poziție).
class ToolSegment {
  const ToolSegment(this.x0, this.z0, this.x1, this.z1, this.rapid);
  final double x0;
  final double z0;
  final double x1;
  final double z1;
  final bool rapid;
}

final RegExp _word = RegExp(r'([A-Z])\s*(-?(?:\d+\.?\d*|\.\d+))');

/// Citește G-code-ul generat (G00/G01 pe X/Z) și întoarce segmentele.
/// Liniile cu G53/G28 (poziții mașină), G76, G50 și retragerile pe G54–G59
/// nu se desenează; după ele poziția curentă devine necunoscută.
List<ToolSegment> parseToolpath(String code) {
  final segments = <ToolSegment>[];
  double? x;
  double? z;
  int? mode;

  for (final raw in code.split('\n')) {
    final line = raw.replaceAll(RegExp(r'\([^)]*\)'), '').toUpperCase();
    double? nx;
    double? nz;
    var skip = false;
    var workOffset = false;

    for (final m in _word.allMatches(line)) {
      final c = m.group(1)!;
      final v = double.parse(m.group(2)!);
      if (c == 'G') {
        final g = v.round();
        if (g == 0) {
          mode = 0;
        } else if (g == 1) {
          mode = 1;
        } else if (g == 53 || g == 28 || g == 76 || g == 50) {
          skip = true;
        } else if (g >= 54 && g <= 59) {
          workOffset = true;
        }
      } else if (c == 'X') {
        nx = v;
      } else if (c == 'Z') {
        nz = v;
      }
    }

    final hasAxes = nx != null || nz != null;
    if (skip || (workOffset && hasAxes)) {
      x = null;
      z = null;
      continue;
    }
    if (mode == null || !hasAxes) continue;

    final px = x;
    final pz = z;
    x = nx ?? x;
    z = nz ?? z;
    if (px != null && pz != null && x != null && z != null) {
      segments.add(ToolSegment(px, pz, x, z, mode == 0));
    }
  }
  return segments;
}
