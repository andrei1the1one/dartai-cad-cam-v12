import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';
import '../services/cam_engine.dart';
import '../services/cam_engine_v10_9.dart';
import '../services/cam_engine_v11_0.dart';
import '../models/planar_profile.dart';
import '../services/cam_job_pipeline.dart';

class CamWorkspaceScreen extends StatefulWidget {
  const CamWorkspaceScreen({super.key});
  @override
  State<CamWorkspaceScreen> createState() => _CamWorkspaceScreenState();
}

class _CamWorkspaceScreenState extends State<CamWorkspaceScreen> {
  final _x = TextEditingController(text: '80');
  final _y = TextEditingController(text: '50');
  final _depth = TextEditingController(text: '5');
  final _tool = TextEditingController(text: '10');
  final _polygon = TextEditingController(text: '0,0; 80,0; 80,50; 0,50');
  CamResult? _preview;
  StockSimulationResult? _simulation;
  String? _error;
  String _strategy = 'pocket';

  @override
  void dispose() { _x.dispose(); _y.dispose(); _depth.dispose(); _tool.dispose(); _polygon.dispose(); super.dispose(); }

  void _run() {
    try {
      final x=double.parse(_x.text), y=double.parse(_y.text), depth=double.parse(_depth.text), diameter=double.parse(_tool.text);
      final tool=CamTool(diameterMm:diameter,vcMMin:180,feedMmMin:600,maxRpm:8000,stepdownMm:2,stepoverPercent:40);
      late final CamResult result;
      var simMinX = 0.0, simMinY = 0.0, simMaxX = x, simMaxY = y;
      if (_strategy == 'pocket') {
        result = const CamEngineV109().rectangularPocket(minX:0,minY:0,maxX:x,maxY:y,topZ:0,depthMm:depth,tool:tool);
      } else if (_strategy == 'face') {
        result = CamEngine().faceRaster(minX:0,minY:0,maxX:x,maxY:y,topZ:0,depthMm:depth,tool:tool);
      } else {
        final points = _polygon.text.split(';').map((pair) {
          final xy = pair.trim().split(',');
          if (xy.length != 2) throw const FormatException('Folosește formatul X,Y; X,Y; X,Y.');
          return Point2D(double.parse(xy[0].trim()), double.parse(xy[1].trim()));
        }).toList(growable: false);
        final profile = PlanarProfile(name:'Contur introdus', points:points);
        final issues = profile.validate();
        if (issues.isNotEmpty) throw ArgumentError(issues.join('\n'));
        simMinX = points.map((p)=>p.x).reduce((a,b)=>a<b?a:b);
        simMaxX = points.map((p)=>p.x).reduce((a,b)=>a>b?a:b);
        simMinY = points.map((p)=>p.y).reduce((a,b)=>a<b?a:b);
        simMaxY = points.map((p)=>p.y).reduce((a,b)=>a>b?a:b);
        result = const CamEngineV110().convexContour(profile:profile,topZ:0,depthMm:depth,tool:tool);
      }
      final sim=const StockHeightFieldSimulator().simulate(preview:result,minX:simMinX,minY:simMinY,maxX:simMaxX,maxY:simMaxY,
        topZ:0,bottomZ:-depth-1,toolDiameterMm:diameter,resolutionMm:1);
      setState(() { _preview=result; _simulation=sim; _error=null; });
    } catch(e) { setState(() { _error=e.toString(); _preview=null; _simulation=null; }); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${AppStrings.t('cam_engine')} 11.0')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(
        AppStrings.t('cam_workspace_intro'),
      ))),
      DropdownButtonFormField<String>(value:_strategy,decoration:const InputDecoration(labelText:'Strategie frezare',border:OutlineInputBorder()),items:const [DropdownMenuItem(value:'pocket',child:Text('Buzunar dreptunghiular 2.5D')),DropdownMenuItem(value:'face',child:Text('Planare raster')),DropdownMenuItem(value:'polygon',child:Text('Contur poligonal convex — offset freză'))],onChanged:(v){if(v!=null)setState(()=>_strategy=v);}),
      if(_strategy=='polygon') ...[const SizedBox(height:10), TextField(controller:_polygon,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Vârfuri XY (mm)',hintText:'0,0; 80,0; 80,50; 0,50',helperText:'Introdu punctele în ordine, separate prin punct și virgulă. Doar poligoane convexe.',border:OutlineInputBorder()))],
      const SizedBox(height:10),
      _field(AppStrings.t('cam_stock_width'),_x), _field(AppStrings.t('cam_stock_length'),_y),
      _field(AppStrings.t('cam_depth'),_depth), _field(AppStrings.t('cam_tool_diameter'),_tool),
      FilledButton.icon(onPressed:_run,icon:const Icon(Icons.play_arrow),label:Text(AppStrings.t('cam_run'))),
      if(_error!=null) Card(color:Theme.of(context).colorScheme.errorContainer,child:Padding(padding:const EdgeInsets.all(12),child:Text(_error!))),
      if(_preview!=null && _simulation!=null) ...[
        const SizedBox(height:12), Text(AppStrings.t('cam_preview_result'),style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
        _metric(AppStrings.t('cam_moves'),_preview!.moves.length.toString()),
        _metric(AppStrings.t('cam_spindle'), '${_preview!.spindleRpm} RPM'),
        _metric(AppStrings.t('cam_cut_length'),'${_preview!.estimatedCutLengthMm.toStringAsFixed(1)} mm'),
        const Divider(), Text(AppStrings.t('cam_stock_sim'),style:TextStyle(fontWeight:FontWeight.bold)),
        _metric(AppStrings.t('cam_cells'),_simulation!.changedCells.toString()),
        _metric(AppStrings.t('cam_samples'),_simulation!.samplesEvaluated.toString()),
        _metric(AppStrings.t('cam_grid'), '${_simulation!.widthCells} × ${_simulation!.heightCells}'),
        _metric(AppStrings.t('cam_outside'),_simulation!.outsideSamples.toString()),
        _metric(AppStrings.t('cam_overcut'),_simulation!.belowBottomSamples.toString()),
        ..._preview!.warnings.map((w)=>ListTile(dense:true,leading:const Icon(Icons.info_outline),title:Text(w))),
        ..._simulation!.warnings.map((w)=>ListTile(dense:true,leading:const Icon(Icons.warning_amber),title:Text(w))),
      ],
      const SizedBox(height:16),
      Text(AppStrings.t('cam_limitations'),style:TextStyle(fontWeight:FontWeight.w600)),
    ]),
  );

  Widget _field(String label,TextEditingController c)=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(
    controller:c,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label,border:const OutlineInputBorder())));
  Widget _metric(String label,String value)=>ListTile(dense:true,title:Text(label),trailing:Text(value,style:const TextStyle(fontWeight:FontWeight.bold)));
}
