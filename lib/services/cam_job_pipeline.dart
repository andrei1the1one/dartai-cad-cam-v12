import '../core/manufacturing/manufacturing_job.dart';
import 'cam_engine.dart';

/// Leagă preview-urile CAM de operațiile, sculele și profilul exact din Job IR.
/// Nu generează NC și nu ocolește calificarea postprocesorului.
class CamBoundOperation {
  const CamBoundOperation({required this.operationId, required this.toolId, required this.preview});
  final String operationId;
  final String toolId;
  final CamResult preview;
}

class CamJobPipelineResult {
  const CamJobPipelineResult({required this.audit, required this.operations, required this.warnings, required this.bindingErrors});
  final ManufacturingJobAudit audit;
  final List<CamBoundOperation> operations;
  final List<String> warnings;
  final List<String> bindingErrors;
  bool get isPreviewOnly => true;
  bool get canContinueToPostprocessor => audit.mayPostProcess && operations.isNotEmpty && bindingErrors.isEmpty;
}

class CamJobPipeline {
  CamJobPipelineResult bind({required ManufacturingJob job, required MachineCapabilityProfile? machine,
    required List<CamBoundOperation> operations}) {
    final audit = ManufacturingJobValidator.validate(job, machine: machine);
    final findings = <String>[];
    final jobOps = {for (final op in job.operations.where((e) => e.enabled)) op.id: op};
    final tools = {for (final tool in job.tools) tool.id: tool};
    final seen = <String>{};
    for (final bound in operations) {
      final op = jobOps[bound.operationId];
      final tool = tools[bound.toolId];
      if (op == null) { findings.add('Operația ${bound.operationId} nu există sau este dezactivată în Job IR.'); continue; }
      if (seen.contains(bound.operationId)) { findings.add('Operația ${bound.operationId} are mai multe preview-uri asociate.'); continue; }
      if (op.toolId != bound.toolId || tool == null) { findings.add('Scula preview-ului nu corespunde operației ${op.label}.'); continue; }
      seen.add(bound.operationId);
      if (!_strategyMatches(op.kind, bound.preview.strategy)) {
        findings.add('Strategia CAM ${bound.preview.strategy.name} nu corespunde operației ${op.kind.name}.');
      }
      if ((tool.diameterMm - _previewDiameter(bound.preview)).abs() > 1e-6) {
        findings.add('Diametrul sculei CAM nu corespunde sculei ${tool.label} din Job IR.');
      }
      if (!bound.preview.isPreviewOnly) findings.add('Rezultatul CAM nu este marcat exclusiv preview.');
    }
    for (final op in job.operations.where((e) => e.enabled)) {
      if (!seen.contains(op.id)) findings.add('Lipsește preview-ul CAM pentru operația ${op.label}.');
    }
    return CamJobPipelineResult(audit: audit, operations: List.unmodifiable(operations),
      bindingErrors: List.unmodifiable(findings), warnings: List.unmodifiable([...findings, 'Traseele rămân preview geometric; nu sunt NC executabil.',
        'Este necesară simulare independentă, verificarea cinematicii și aprobarea operatorului.']));
  }

  bool _strategyMatches(ManufacturingOperationKind kind, CamStrategy strategy) {
    switch (strategy) {
      case CamStrategy.turningProfileRoughing:
      case CamStrategy.turningProfileFinishing:
        return kind == ManufacturingOperationKind.turningProfile;
      case CamStrategy.faceRaster:
        return kind == ManufacturingOperationKind.facing;
      case CamStrategy.contour2d:
        return kind == ManufacturingOperationKind.contouring;
      case CamStrategy.drillingPeck:
        return kind == ManufacturingOperationKind.drilling;
    }
  }

  double _previewDiameter(CamResult result) => result.toolDiameterMm;
}

/// Simulare discretă de îndepărtare material pentru frezare 2.5D.
/// Model height-field: fără portscule, bacuri, dispozitive sau cinematică.
class StockHeightFieldSimulator {
  const StockHeightFieldSimulator();

  StockSimulationResult simulate({required CamResult preview, required double minX, required double minY,
    required double maxX, required double maxY, required double topZ, required double bottomZ,
    required double toolDiameterMm, double resolutionMm = 1.0}) {
    final values = [minX,minY,maxX,maxY,topZ,bottomZ,toolDiameterMm,resolutionMm];
    if (values.any((v) => !v.isFinite) || maxX <= minX || maxY <= minY || bottomZ >= topZ ||
        toolDiameterMm <= 0 || resolutionMm <= 0 || resolutionMm > toolDiameterMm) {
      throw ArgumentError('Dimensiunile semifabricatului, sculei și rezoluția sunt invalide.');
    }
    final nx = ((maxX-minX)/resolutionMm).ceil()+1;
    final ny = ((maxY-minY)/resolutionMm).ceil()+1;
    if (nx * ny > 250000) throw ArgumentError('Grila depășește limita de 250.000 celule.');
    final heights = List<double>.filled(nx*ny, topZ);
    final changed = <int>{}; var outside = 0; var overcut = 0; var samples = 0;
    CamMove? previous;
    final radius = toolDiameterMm/2;
    for (final move in preview.moves) {
      if (move.type != CamMoveType.rapid && previous != null) {
        final dx=move.x-previous.x, dy=move.y-previous.y, dz=move.z-previous.z;
        final steps=((_sqrt(dx*dx+dy*dy+dz*dz)/(resolutionMm*0.5)).ceil()).clamp(1,10000).toInt();
        for(var s=0;s<=steps;s++) {
          samples++;
          if(samples>500000) throw ArgumentError('Simularea depășește limita de 500.000 eșantioane pentru Android.');
          final t=s/steps, x=previous.x+dx*t, y=previous.y+dy*t, z=previous.z+dz*t;
          if(x<minX-radius || x>maxX+radius || y<minY-radius || y>maxY+radius) { outside++; continue; }
          if(z<bottomZ) { overcut++; continue; }
          final ix0=((x-radius-minX)/resolutionMm).floor().clamp(0,nx-1).toInt();
          final ix1=((x+radius-minX)/resolutionMm).ceil().clamp(0,nx-1).toInt();
          final iy0=((y-radius-minY)/resolutionMm).floor().clamp(0,ny-1).toInt();
          final iy1=((y+radius-minY)/resolutionMm).ceil().clamp(0,ny-1).toInt();
          for(var iy=iy0;iy<=iy1;iy++) for(var ix=ix0;ix<=ix1;ix++) {
            final cx=minX+ix*resolutionMm, cy=minY+iy*resolutionMm;
            if((cx-x)*(cx-x)+(cy-y)*(cy-y)>radius*radius) continue;
            final index=iy*nx+ix;
            if(z<heights[index]) { heights[index]=z; changed.add(index); }
          }
        }
      }
      previous=move;
    }
    final minRemaining=heights.reduce((a,b)=>a<b?a:b);
    return StockSimulationResult(widthCells:nx,heightCells:ny,changedCells:changed.length,
      outsideSamples:outside,belowBottomSamples:overcut,samplesEvaluated:samples,minRemainingZ:minRemaining,
      warnings: const ['Simulare discretă height-field 2.5D; rezultatul nu reprezintă simulare solidă B-rep.',
        'Nu sunt modelate portscula, dispozitivele, bacurile, axele mașinii sau coliziunile reale.']);
  }
  static double _sqrt(double v) { if(v<=0)return 0; double x = v > 1 ? v : 1.0; for(var i=0;i<24;i++) x=(x+v/x)/2; return x; }
}

class StockSimulationResult {
  const StockSimulationResult({required this.widthCells,required this.heightCells,required this.changedCells,
    required this.outsideSamples,required this.belowBottomSamples,required this.samplesEvaluated,required this.minRemainingZ,required this.warnings});
  final int widthCells,heightCells,changedCells,outsideSamples,belowBottomSamples,samplesEvaluated;
  final double minRemainingZ;
  final List<String> warnings;
  bool get hasPotentialOvercut => belowBottomSamples>0;
  bool get hasPotentialOutOfStockMotion => outsideSamples>0;
}
