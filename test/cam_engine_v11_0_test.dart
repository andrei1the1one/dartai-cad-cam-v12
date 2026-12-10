import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/models/planar_profile.dart';
import 'package:dartai_cad_cam/services/cam_engine.dart';
import 'package:dartai_cad_cam/services/cam_engine_v11_0.dart';

void main() {
  const engine = CamEngineV110();
  const tool = CamTool(
    diameterMm: 4,
    vcMMin: 160,
    feedMmMin: 400,
    maxRpm: 8000,
    stepdownMm: 2,
    stepoverPercent: 40,
  );

  test('offsets a convex rectangle by tool radius and creates depth layers', () {
    const profile = PlanarProfile(
      name: 'rectangle',
      points: [Point2D(0, 0), Point2D(40, 0), Point2D(40, 30), Point2D(0, 30)],
    );
    final result = engine.convexContour(profile: profile, topZ: 0, depthMm: 4, tool: tool);
    expect(result.moves.length, 14); // 2 layers × (rapid + plunge + 3 feeds + close + retract)
    expect(result.moves.first.x, closeTo(2, 1e-6));
    expect(result.moves.first.y, closeTo(2, 1e-6));
    expect(result.moves.where((m) => m.type == CamMoveType.plunge).length, 2);
    expect(result.isPreviewOnly, isTrue);
  });

  test('rejects concave polygon instead of producing unsafe offset', () {
    const profile = PlanarProfile(
      name: 'concave',
      points: [Point2D(0, 0), Point2D(30, 0), Point2D(15, 10), Point2D(30, 30), Point2D(0, 30)],
    );
    expect(
      () => engine.convexContour(profile: profile, topZ: 0, depthMm: 2, tool: tool),
      throwsArgumentError,
    );
  });

  test('rejects cutter too large for the polygon', () {
    const profile = PlanarProfile(
      name: 'small',
      points: [Point2D(0, 0), Point2D(3, 0), Point2D(3, 3), Point2D(0, 3)],
    );
    expect(
      () => engine.convexContour(profile: profile, topZ: 0, depthMm: 2, tool: tool),
      throwsArgumentError,
    );
  });
}
