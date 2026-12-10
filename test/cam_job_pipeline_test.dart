import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/core/manufacturing/manufacturing_job.dart';
import 'package:dartai_cad_cam/models/planar_profile.dart';
import 'package:dartai_cad_cam/services/cam_engine.dart';
import 'package:dartai_cad_cam/services/cam_job_pipeline.dart';

void main() {
  const tool = CamTool(diameterMm: 10, vcMMin: 150, feedMmMin: 400, maxRpm: 6000, stepdownMm: 2, stepoverPercent: 40);
  const machine = MachineCapabilityProfile(id:'mill-test',machineName:'Test mill',controller:'Generic test profile',
    availableAxes:{CncAxis.x,CncAxis.y,CncAxis.z},emitterAxes:{CncAxis.x,CncAxis.y,CncAxis.z},
    supportedOperations:{ManufacturingOperationKind.contouring},postProcessorId:'none',machineValidated:false);
  final job = ManufacturingJob(id:'job-1',name:'Test job',units:'mm',machineProfileId:'mill-test',material:'Aluminium test',
    stockDescription:'80x50x10 mm block',dimensions:[],tools:[const ToolDefinition(id:'T1',label:'End mill 10',toolType:'end_mill',diameterMm:10)],
    operations:[const ManufacturingOperation(id:'op-1',order:1,kind:ManufacturingOperationKind.contouring,label:'Contour',
      requiredAxes:{CncAxis.x,CncAxis.y,CncAxis.z},toolId:'T1')]);
  final preview = CamEngine().contour2d(profile:const PlanarProfile(name:'square',points:[Point2D(10,10),Point2D(70,10),Point2D(70,40),Point2D(10,40)]),
    topZ:0,depthMm:3,tool:tool);

  test('CAM preview is bound to the exact Manufacturing Job IR operation and tool', () {
    final result=CamJobPipeline().bind(job:job,machine:machine,operations:[CamBoundOperation(operationId:'op-1',toolId:'T1',preview:preview)]);
    expect(result.isPreviewOnly,isTrue);
    expect(result.warnings.where((w)=>w.contains('Lipsește preview')),isEmpty);
    expect(result.warnings.where((w)=>w.contains('Diametrul sculei')),isEmpty);
  });

  test('pipeline rejects a CAM strategy incompatible with the IR operation', () {
    final raster = CamEngine().faceRaster(minX:0,minY:0,maxX:40,maxY:30,topZ:0,depthMm:2,tool:tool);
    final result=CamJobPipeline().bind(job:job,machine:machine,operations:[CamBoundOperation(operationId:'op-1',toolId:'T1',preview:raster)]);
    expect(result.bindingErrors.any((w)=>w.contains('Strategia CAM')),isTrue);
    expect(result.canContinueToPostprocessor,isFalse);
  });

  test('pipeline reports missing operation preview and wrong tool', () {
    final result=CamJobPipeline().bind(job:job,machine:machine,operations:[CamBoundOperation(operationId:'op-1',toolId:'T2',preview:preview)]);
    expect(result.warnings.any((w)=>w.contains('Scula preview-ului')),isTrue);
    expect(result.warnings.any((w)=>w.contains('Lipsește preview')),isTrue);
  });

  test('2.5D height-field simulation removes material and bounds grid size', () {
    final raster=CamEngine().faceRaster(minX:0,minY:0,maxX:40,maxY:30,topZ:0,depthMm:2,tool:tool);
    final sim=const StockHeightFieldSimulator().simulate(preview:raster,minX:0,minY:0,maxX:40,maxY:30,
      topZ:0,bottomZ:-5,toolDiameterMm:10,resolutionMm:1);
    expect(sim.changedCells,greaterThan(0));
    expect(sim.hasPotentialOvercut,isFalse);
    expect(()=>const StockHeightFieldSimulator().simulate(preview:raster,minX:0,minY:0,maxX:1000,maxY:1000,
      topZ:0,bottomZ:-5,toolDiameterMm:10,resolutionMm:0.1),throwsArgumentError);
  });
}
