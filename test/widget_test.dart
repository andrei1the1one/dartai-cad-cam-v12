import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/toolpath.dart';
import 'package:dartai_cad_cam/widgets/toolpath_painter.dart';

void main() {
  testWidgets('ToolpathPainter renders parsed NC segments', (tester) async {
    final segments = parseToolpath('O1000\nG00 X20 Z2\nG01 X20 Z-10\nM30\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomPaint(
            size: const Size(200, 120),
            painter: ToolpathPainter(segments),
          ),
        ),
      ),
    );
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
