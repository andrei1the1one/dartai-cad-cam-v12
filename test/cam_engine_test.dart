import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/models/planar_profile.dart';
import 'package:dartai_cad_cam/services/cam_engine.dart';

void main() {
  const tool = CamTool(diameterMm: 10, vcMMin: 180, feedMmMin: 600,
    maxRpm: 8000, stepdownMm: 2, stepoverPercent: 40);

  test('RPM respects maximum spindle speed', () {
    expect(CamEngine.spindleRpm(vcMMin: 180, diameterMm: 10, maxRpm: 5000), 5000);
  });

  test('face raster generates layered moves inside tool-radius boundary', () {
    final r = CamEngine().faceRaster(minX: 0, minY: 0, maxX: 80, maxY: 50,
      topZ: 0, depthMm: 5, tool: tool);
    expect(r.strategy, CamStrategy.faceRaster);
    expect(r.moves, isNotEmpty);
    expect(r.moves.every((m) => m.x >= 5 && m.x <= 75 && m.y >= 5 && m.y <= 45 || m.z > 0), isTrue);
    expect(r.isPreviewOnly, isTrue);
    expect(r.warnings, isNotEmpty);
  });

  test('2D contour rejects self-intersecting or degenerate profile', () {
    const p = PlanarProfile(name: 'square', points: [Point2D(0,0),Point2D(30,0),Point2D(30,30),Point2D(0,30)]);
    final r=CamEngine().contour2d(profile:p,topZ:0,depthMm:3,tool:tool);
    expect(r.moves.where((m)=>m.type==CamMoveType.feed), isNotEmpty);
    expect(()=>CamEngine().contour2d(profile:const PlanarProfile(name:'bad',points:[Point2D(0,0),Point2D(1,1)]),topZ:0,depthMm:2,tool:tool),throwsArgumentError);
  });

  test('peck drilling creates intermediate retracts', () {
    final r=CamEngine().drillingPeck(holes:const [Point2D(10,10)],topZ:0,depthMm:10,peckMm:3,tool:tool);
    expect(r.moves.where((m)=>m.type==CamMoveType.plunge).length,4);
    expect(r.moves.where((m)=>m.type==CamMoveType.rapid).length,5);
  });

  test('turning profile validates stock envelope and creates passes', () {
    final r=CamEngine().turningProfile(xzDiameterProfile:const [Point2D(28,0),Point2D(24,-20),Point2D(20,-40)],
      stockDiameterMm:32,radialDepthMm:1,tool:tool,finishing:false);
    expect(r.strategy,CamStrategy.turningProfileRoughing);
    expect(r.moves.where((m)=>m.type==CamMoveType.feed),isNotEmpty);
    expect(()=>CamEngine().turningProfile(xzDiameterProfile:const [Point2D(40,0),Point2D(20,-20)],stockDiameterMm:32,radialDepthMm:1,tool:tool,finishing:true),throwsArgumentError);
  });
}
