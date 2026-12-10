import '../models/planar_profile.dart';

/// CAM Engine v2.4: geometric preview moves only. It deliberately does not
/// postprocess or release executable NC programs.
enum CamTechnology { turning, milling }
enum CamStrategy { turningProfileRoughing, turningProfileFinishing, faceRaster, contour2d, drillingPeck }
enum CamMoveType { rapid, feed, plunge }

class CamMove {
  const CamMove({required this.x, required this.y, required this.z, required this.type, this.pass = 0});
  /// Turning: X is diameter and Z is axial. Milling: X/Y are planar, Z axial.
  final double x, y, z;
  final CamMoveType type;
  final int pass;
}

class CamTool {
  const CamTool({required this.diameterMm, required this.vcMMin, required this.feedMmMin,
    this.maxRpm = 12000, this.stepdownMm = 1, this.stepoverPercent = 40});
  final double diameterMm, vcMMin, feedMmMin, maxRpm, stepdownMm, stepoverPercent;
  List<String> validate() {
    final e = <String>[];
    if (!_positive(diameterMm)) e.add('Diametrul sculei trebuie să fie pozitiv.');
    if (!_positive(vcMMin)) e.add('Vc trebuie să fie pozitiv.');
    if (!_positive(feedMmMin)) e.add('Avansul trebuie să fie pozitiv.');
    if (!_positive(maxRpm)) e.add('Turația maximă trebuie să fie pozitivă.');
    if (!_positive(stepdownMm)) e.add('Adâncimea axială trebuie să fie pozitivă.');
    if (!_positive(stepoverPercent) || stepoverPercent > 90) e.add('Step-over trebuie să fie >0 și <=90%.');
    return e;
  }
}

class CamResult {
  const CamResult({required this.strategy, required this.moves, required this.warnings,
    required this.spindleRpm, required this.estimatedCutLengthMm, required this.toolDiameterMm});
  final CamStrategy strategy;
  final List<CamMove> moves;
  final List<String> warnings;
  final int spindleRpm;
  final double estimatedCutLengthMm;
  final double toolDiameterMm;
  bool get isPreviewOnly => true;
}

class CamEngine {
  static const _eps = 1e-8;

  /// Calculates RPM from Vc. No material-specific cutting recommendation is made.
  static int spindleRpm({required double vcMMin, required double diameterMm, required double maxRpm}) {
    if (!_positive(vcMMin) || !_positive(diameterMm) || !_positive(maxRpm)) {
      throw ArgumentError('Vc, diametrul și limita RPM trebuie să fie pozitive.');
    }
    final rpm = (1000 * vcMMin / (3.141592653589793 * diameterMm)).floor();
    return rpm.clamp(1, maxRpm.floor()).toInt();
  }

  /// Creates profile-following turning passes. Offset is a preview envelope,
  /// not a mathematically compensated insert-nose toolpath.
  CamResult turningProfile({required List<Point2D> xzDiameterProfile,
    required double stockDiameterMm, required double radialDepthMm,
    required CamTool tool, required bool finishing}) {
    _requireTool(tool);
    if (xzDiameterProfile.length < 2 || !_positive(stockDiameterMm) || !_positive(radialDepthMm)) {
      throw ArgumentError('Profilul trebuie să aibă minimum 2 puncte; semifabricatul și ap-ul trebuie pozitive.');
    }
    for (final p in xzDiameterProfile) {
      if (!p.x.isFinite || !p.y.isFinite || p.x <= 0 || p.x > stockDiameterMm || p.y > _eps) {
        throw ArgumentError('Profil invalid: X=diametru pozitiv în semifabricat, Z<=0.');
      }
    }
    final minD = xzDiameterProfile.map((p) => p.x).reduce((a,b) => a < b ? a : b);
    final moves = <CamMove>[];
    if (finishing) {
      moves.add(CamMove(x: xzDiameterProfile.first.x, y: 0, z: 2, type: CamMoveType.rapid));
      for (var i=0; i<xzDiameterProfile.length; i++) {
        final p=xzDiameterProfile[i];
        moves.add(CamMove(x:p.x,y:0,z:p.y,type:CamMoveType.feed,pass:1));
      }
    } else {
      var pass=0;
      for (var d=stockDiameterMm-2*radialDepthMm; d>=minD-_eps; d-=2*radialDepthMm) {
        pass++;
        moves.add(CamMove(x:d,y:0,z:2,type:CamMoveType.rapid,pass:pass));
        for (final p in xzDiameterProfile) {
          final x = p.x > d ? d : p.x;
          moves.add(CamMove(x:x,y:0,z:p.y,type:CamMoveType.feed,pass:pass));
        }
        moves.add(CamMove(x:stockDiameterMm+2,y:0,z:2,type:CamMoveType.rapid,pass:pass));
      }
      if (pass == 0) throw ArgumentError('Nu există adaos de degroșat pentru parametrii furnizați.');
    }
    return _result(finishing?CamStrategy.turningProfileFinishing:CamStrategy.turningProfileRoughing,
      moves, tool, minD, ['Preview geometric simplificat; nu calculează offset-ul real al razei vârfului.',
      'Nu verifică bacuri, portsculă, cinematică, limite de axe sau coliziuni.',
      'X este interpretat ca diametru, iar Z ca poziție axială.']);
  }

  /// 2.5D face milling raster over a rectangular boundary. The tool centre
  /// stays one radius inside the rectangle; no arbitrary polygon offset is implied.
  CamResult faceRaster({required double minX, required double minY, required double maxX,
    required double maxY, required double topZ, required double depthMm, required CamTool tool}) {
    _requireTool(tool);
    final r=tool.diameterMm/2;
    if (![minX,minY,maxX,maxY,topZ,depthMm].every((v)=>v.isFinite) ||
      maxX-minX<=tool.diameterMm || maxY-minY<=tool.diameterMm || !_positive(depthMm)) {
      throw ArgumentError('Domeniu de frezare invalid sau prea mic față de diametrul sculei.');
    }
    final sx=minX+r, ex=maxX-r, sy=minY+r, ey=maxY-r;
    final stepover=tool.diameterMm*tool.stepoverPercent/100;
    final layers=(depthMm/tool.stepdownMm).ceil();
    final moves=<CamMove>[];
    for(var layer=1;layer<=layers;layer++) {
      final z=topZ-depthMm*layer/layers;
      var y=sy; var forward=true;
      moves.add(CamMove(x:sx,y:y,z:topZ+2,type:CamMoveType.rapid,pass:layer));
      moves.add(CamMove(x:sx,y:y,z:z,type:CamMoveType.plunge,pass:layer));
      while(y<=ey+_eps) {
        moves.add(CamMove(x:forward?ex:sx,y:y,z:z,type:CamMoveType.feed,pass:layer));
        y+=stepover; if(y<=ey+_eps) moves.add(CamMove(x:forward?ex:sx,y:y,z:z,type:CamMoveType.feed,pass:layer));
        forward=!forward;
      }
      moves.add(CamMove(x:forward?ex:sx,y:ey,z:topZ+2,type:CamMoveType.rapid,pass:layer));
    }
    return _result(CamStrategy.faceRaster,moves,tool,tool.diameterMm,
      ['Raster 2.5D pentru limită dreptunghiulară; nu este pocketing pentru contur arbitrar.',
       'Nu include compensare G41/G42, intrare elicoidală sau verificare de coliziune.']);
  }

  /// Centreline contour preview for a closed planar profile; no cutter offset.
  CamResult contour2d({required PlanarProfile profile, required double topZ,
    required double depthMm, required CamTool tool}) {
    _requireTool(tool);
    final issues=profile.validate();
    if(issues.isNotEmpty) throw ArgumentError(issues.join('\n'));
    if(!_positive(depthMm)) throw ArgumentError('Adâncimea trebuie să fie pozitivă.');
    final layers=(depthMm/tool.stepdownMm).ceil();
    final moves=<CamMove>[];
    for(var layer=1;layer<=layers;layer++) {
      final z=topZ-depthMm*layer/layers;
      final first=profile.points.first;
      moves.add(CamMove(x:first.x,y:first.y,z:topZ+2,type:CamMoveType.rapid,pass:layer));
      moves.add(CamMove(x:first.x,y:first.y,z:z,type:CamMoveType.plunge,pass:layer));
      for(final p in profile.points.skip(1)) moves.add(CamMove(x:p.x,y:p.y,z:z,type:CamMoveType.feed,pass:layer));
      moves.add(CamMove(x:first.x,y:first.y,z:z,type:CamMoveType.feed,pass:layer));
      moves.add(CamMove(x:first.x,y:first.y,z:topZ+2,type:CamMoveType.rapid,pass:layer));
    }
    return _result(CamStrategy.contour2d,moves,tool,tool.diameterMm,
      ['Contur pe linia geometrică; raza frezei NU este compensată.',
       'Verifică sensul de rotație, climb/conventional, prinderea și adaosul înainte de utilizare.']);
  }

  CamResult drillingPeck({required List<Point2D> holes, required double topZ,
    required double depthMm, required double peckMm, required CamTool tool}) {
    _requireTool(tool);
    if(holes.isEmpty || !_positive(depthMm) || !_positive(peckMm)) throw ArgumentError('Găuri, adâncime și peck valide sunt obligatorii.');
    final moves=<CamMove>[];
    for(var i=0;i<holes.length;i++) {
      final h=holes[i]; if(!h.x.isFinite || !h.y.isFinite) throw ArgumentError('Coordonată gaură invalidă.');
      moves.add(CamMove(x:h.x,y:h.y,z:topZ+2,type:CamMoveType.rapid,pass:i+1));
      var depth=0.0;
      while(depth<depthMm-_eps) {
        depth=(depth+peckMm).clamp(0,depthMm).toDouble();
        moves.add(CamMove(x:h.x,y:h.y,z:topZ-depth,type:CamMoveType.plunge,pass:i+1));
        if(depth<depthMm) moves.add(CamMove(x:h.x,y:h.y,z:topZ+1,type:CamMoveType.rapid,pass:i+1));
      }
      moves.add(CamMove(x:h.x,y:h.y,z:topZ+2,type:CamMoveType.rapid,pass:i+1));
    }
    return _result(CamStrategy.drillingPeck,moves,tool,tool.diameterMm,
      ['Ciclu de găurire reprezentat ca mișcări preview, nu ca G-code canned cycle.',
       'Nu se verifică tipul burghiului, evacuarea așchiilor, coolant sau adâncimea sigură.']);
  }

  CamResult _result(CamStrategy strategy,List<CamMove> moves,CamTool tool,double diameter,List<String> warnings) {
    var length=0.0; CamMove? prev;
    for(final m in moves) { if(prev!=null && m.type!=CamMoveType.rapid) {
      final dx=m.x-prev.x,dy=m.y-prev.y,dz=m.z-prev.z;
      length+=_sqrt(dx*dx+dy*dy+dz*dz);
    } prev=m; }
    return CamResult(strategy:strategy,moves:List.unmodifiable(moves),warnings:List.unmodifiable(warnings),
      spindleRpm:spindleRpm(vcMMin:tool.vcMMin,diameterMm:diameter,maxRpm:tool.maxRpm),estimatedCutLengthMm:length,toolDiameterMm:tool.diameterMm);
  }
  static double _sqrt(double v) { // deterministic Newton iteration avoids extra dependencies
    if(v<=0)return 0; double x = v > 1 ? v : 1.0; for(var i=0;i<24;i++) x=(x+v/x)/2; return x;
  }
  static bool _positive(double v)=>v.isFinite && v>0;
  static void _requireTool(CamTool t) { final e=t.validate(); if(e.isNotEmpty) throw ArgumentError(e.join('\n')); }
}
