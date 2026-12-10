import '../models/planar_profile.dart';
import 'cam_engine.dart';

/// CAM v10.9: bounded preview strategies for rectangular 2.5D pockets and
/// paired XY/UV wire-EDM contours. These are geometric previews, never NC.
class CamEngineV109 {
  const CamEngineV109();
  static const _eps = 1e-8;

  /// Raster pocket preview inside a rectangular boundary. Tool-centre motion
  /// is kept one radius inside the boundary; no arbitrary polygon offset,
  /// corner-radius model, entry helix or rest machining is implied.
  CamResult rectangularPocket({
    required double minX,
    required double minY,
    required double maxX,
    required double maxY,
    required double topZ,
    required double depthMm,
    required CamTool tool,
  }) {
    final toolIssues = tool.validate();
    if (toolIssues.isNotEmpty) throw ArgumentError(toolIssues.join('\n'));
    final values = [minX, minY, maxX, maxY, topZ, depthMm];
    if (values.any((v) => !v.isFinite) || depthMm <= 0 ||
        maxX - minX <= tool.diameterMm || maxY - minY <= tool.diameterMm) {
      throw ArgumentError('Buzunarul trebuie să fie finit, pozitiv și mai mare decât diametrul frezei.');
    }
    final radius = tool.diameterMm / 2;
    final left = minX + radius, right = maxX - radius;
    final bottom = minY + radius, top = maxY - radius;
    final stepover = tool.diameterMm * tool.stepoverPercent / 100;
    final layers = (depthMm / tool.stepdownMm).ceil();
    final moves = <CamMove>[];
    for (var layer = 1; layer <= layers; layer++) {
      final z = topZ - depthMm * layer / layers;
      moves.add(CamMove(x: left, y: bottom, z: topZ + 2, type: CamMoveType.rapid, pass: layer));
      moves.add(CamMove(x: left, y: bottom, z: z, type: CamMoveType.plunge, pass: layer));
      var y = bottom;
      var forward = true;
      while (true) {
        moves.add(CamMove(x: forward ? right : left, y: y, z: z, type: CamMoveType.feed, pass: layer));
        if (y + stepover > top + _eps) break;
        y += stepover;
        moves.add(CamMove(x: forward ? right : left, y: y, z: z, type: CamMoveType.feed, pass: layer));
        forward = !forward;
      }
      if ((moves.last.y - top).abs() > _eps) {
        moves.add(CamMove(x: forward ? right : left, y: top, z: z, type: CamMoveType.feed, pass: layer));
      }
      moves.add(CamMove(x: moves.last.x, y: moves.last.y, z: topZ + 2, type: CamMoveType.rapid, pass: layer));
    }
    var length = 0.0;
    CamMove? previous;
    for (final m in moves) {
      if (previous != null && m.type != CamMoveType.rapid) {
        final dx = m.x - previous.x, dy = m.y - previous.y, dz = m.z - previous.z;
        length += _sqrt(dx * dx + dy * dy + dz * dz);
      }
      previous = m;
    }
    return CamResult(strategy: CamStrategy.faceRaster, moves: List.unmodifiable(moves),
      warnings: const [
        'Preview pocket dreptunghiular 2.5D; nu calculează offset-uri pentru contururi arbitrare.',
        'Intrarea este reprezentată prin plunge vertical; verifică dacă strategia este permisă de sculă și material.',
        'Nu sunt modelate colțurile reale, portscula, dispozitivele sau coliziunile.',
      ], spindleRpm: CamEngine.spindleRpm(vcMMin: tool.vcMMin, diameterMm: tool.diameterMm, maxRpm: tool.maxRpm),
      estimatedCutLengthMm: length, toolDiameterMm: tool.diameterMm);
  }

  /// Paired XY (lower guide) and UV (upper guide) wire-EDM contour preview.
  /// Both profiles must have corresponding vertices. No kerf, wire-lag,
  /// flushing, technology tables, lead-in/out or machine kinematics applied.
  WireEdmPreviewV109 wireEdmContour({
    required PlanarProfile lowerGuideXY,
    required PlanarProfile upperGuideUV,
    required double workpieceThicknessMm,
  }) {
    final issues = <String>[...lowerGuideXY.validate(), ...upperGuideUV.validate()];
    if (issues.isNotEmpty) throw ArgumentError(issues.join('\n'));
    if (!workpieceThicknessMm.isFinite || workpieceThicknessMm <= 0) {
      throw ArgumentError('Grosimea piesei trebuie să fie pozitivă.');
    }
    if (lowerGuideXY.points.length != upperGuideUV.points.length) {
      throw ArgumentError('Contururile XY și UV trebuie să aibă același număr de vârfuri corespunzătoare.');
    }
    final moves = <WireEdmMoveV109>[];
    for (var i = 0; i < lowerGuideXY.points.length; i++) {
      final lo = lowerGuideXY.points[i];
      final hi = upperGuideUV.points[i];
      moves.add(WireEdmMoveV109(x: lo.x, y: lo.y, u: hi.x, v: hi.y, rapid: i == 0));
    }
    final lo = lowerGuideXY.points.first;
    final hi = upperGuideUV.points.first;
    moves.add(WireEdmMoveV109(x: lo.x, y: lo.y, u: hi.x, v: hi.y, rapid: false, closesContour: true));
    return WireEdmPreviewV109(moves: List.unmodifiable(moves), workpieceThicknessMm: workpieceThicknessMm,
      warnings: const [
        'Preview geometric XY/UV pentru EDM cu fir; nu este program NC.',
        'Nu se aplică kerf/gap, compensare de conicitate, wire-lag sau tabele tehnologice.',
        'Nu sunt validate tensiunea firului, flushing, dielectricul, limita axelor sau cinematica utilajului.',
      ]);
  }

  static double _sqrt(double v) {
    if (v <= 0) return 0;
    double x = v > 1 ? v : 1.0;
    for (var i = 0; i < 24; i++) { x = (x + v / x) / 2; }
    return x;
  }
}

class WireEdmMoveV109 {
  const WireEdmMoveV109({required this.x, required this.y, required this.u, required this.v,
    required this.rapid, this.closesContour = false});
  final double x, y, u, v;
  final bool rapid;
  final bool closesContour;
}

class WireEdmPreviewV109 {
  const WireEdmPreviewV109({required this.moves, required this.workpieceThicknessMm, required this.warnings});
  final List<WireEdmMoveV109> moves;
  final double workpieceThicknessMm;
  final List<String> warnings;
  bool get isPreviewOnly => true;
}
