import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/models/planar_profile.dart';
import 'package:dartai_cad_cam/services/cam_engine.dart';
import 'package:dartai_cad_cam/services/cam_engine_v10_9.dart';

void main() {
  const tool = CamTool(diameterMm: 6, vcMMin: 120, feedMmMin: 300,
    maxRpm: 6000, stepdownMm: 2, stepoverPercent: 40);
  const engine = CamEngineV109();

  test('rectangular pocket creates multiple depth layers and preview warnings', () {
    final result = engine.rectangularPocket(minX: 0, minY: 0, maxX: 40, maxY: 30,
      topZ: 0, depthMm: 5, tool: tool);
    expect(result.moves.where((m) => m.type == CamMoveType.plunge).length, 3);
    expect(result.moves.where((m) => m.type == CamMoveType.feed), isNotEmpty);
    expect(result.isPreviewOnly, isTrue);
    expect(result.warnings, isNotEmpty);
    expect(result.moves.where((m) => m.type != CamMoveType.rapid).every(
      (m) => m.x >= 3 && m.x <= 37 && m.y >= 3 && m.y <= 27), isTrue);
  });

  test('rectangular pocket rejects undersized boundary', () {
    expect(() => engine.rectangularPocket(minX: 0, minY: 0, maxX: 5, maxY: 30,
      topZ: 0, depthMm: 2, tool: tool), throwsArgumentError);
  });

  test('wire EDM creates paired XYUV moves and closes contour', () {
    const lower = PlanarProfile(name: 'lower', points: [Point2D(0,0), Point2D(20,0), Point2D(20,20), Point2D(0,20)]);
    const upper = PlanarProfile(name: 'upper', points: [Point2D(1,1), Point2D(19,1), Point2D(19,19), Point2D(1,19)]);
    final result = engine.wireEdmContour(lowerGuideXY: lower, upperGuideUV: upper, workpieceThicknessMm: 20);
    expect(result.moves.length, 5);
    expect(result.moves.last.closesContour, isTrue);
    expect(result.isPreviewOnly, isTrue);
  });

  test('wire EDM rejects mismatched vertex count', () {
    const lower = PlanarProfile(name: 'lower', points: [Point2D(0,0), Point2D(20,0), Point2D(20,20)]);
    const upper = PlanarProfile(name: 'upper', points: [Point2D(0,0), Point2D(20,0), Point2D(20,20), Point2D(0,20)]);
    expect(() => engine.wireEdmContour(lowerGuideXY: lower, upperGuideUV: upper,
      workpieceThicknessMm: 10), throwsArgumentError);
  });
}
