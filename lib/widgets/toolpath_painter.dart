import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/toolpath.dart';

/// Desenează traiectoria în plan Z (orizontal) / rază (vertical).
/// Roșu = G00 rapid, verde = G01 avans de lucru.
class ToolpathPainter extends CustomPainter {
  ToolpathPainter(this.segments);

  final List<ToolSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;

    var minZ = double.infinity;
    var maxZ = -double.infinity;
    var maxR = 0.0;
    for (final s in segments) {
      minZ = math.min(minZ, math.min(s.z0, s.z1));
      maxZ = math.max(maxZ, math.max(s.z0, s.z1));
      maxR = math.max(maxR, math.max(s.x0.abs(), s.x1.abs()) / 2);
    }
    const margin = 24.0;
    final w = size.width - 2 * margin;
    final h = size.height - 2 * margin;
    final spanZ = (maxZ - minZ) == 0 ? 1.0 : (maxZ - minZ);
    final spanR = maxR == 0 ? 1.0 : maxR;
    final scale = math.min(w / spanZ, h / spanR);

    Offset pt(double z, double x) => Offset(
          margin + (z - minZ) * scale,
          size.height - margin - (x.abs() / 2) * scale,
        );

    final axis = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(margin, size.height - margin),
      Offset(size.width - margin, size.height - margin),
      axis,
    );

    final rapid = Paint()
      ..color = Colors.redAccent.withAlpha(140)
      ..strokeWidth = 1;
    final feed = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 1.8;
    for (final s in segments) {
      canvas.drawLine(
        pt(s.z0, s.x0),
        pt(s.z1, s.x1),
        s.rapid ? rapid : feed,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ToolpathPainter oldDelegate) =>
      oldDelegate.segments != segments;
}
