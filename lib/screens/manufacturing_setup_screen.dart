import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';
import '../services/catalog_repository.dart';
import '../services/setup_export_service.dart';

class ManufacturingSetupScreen extends StatefulWidget {
  const ManufacturingSetupScreen({super.key});
  @override
  State<ManufacturingSetupScreen> createState() => _ManufacturingSetupScreenState();
}

class _ManufacturingSetupScreenState extends State<ManufacturingSetupScreen> {
  final _repo = CatalogRepository.instance;
  final _materialSearch = TextEditingController();
  final _machineSearch = TextEditingController();
  final _toolSearch = TextEditingController();
  List<Map<String, dynamic>> _materials = [], _machines = [], _tools = [], _inventory = [];
  String? _materialId, _machineId;
  bool _loading = true;
  String? _error;
  String t(String key) => AppStrings.t(key);

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _materialSearch.dispose(); _machineSearch.dispose(); _toolSearch.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      await _repo.initialize();
      final values = await Future.wait([_repo.materials(), _repo.machines(), _repo.tools(), _repo.inventory()]);
      final savedMaterial = await _repo.setting('selected_material');
      final savedMachine = await _repo.setting('selected_machine');
      if (!mounted) return;
      setState(() { _materials=values[0]; _machines=values[1]; _tools=values[2]; _inventory=values[3];
        _materialId = _materials.any((m)=>m['id']==savedMaterial) ? savedMaterial : null;
        _machineId = _machines.any((m)=>m['id']==savedMachine) ? savedMachine : null;
        _loading=false; _error=null; });
    } catch (e) { if (mounted) setState(() { _loading=false; _error='$e'; }); }
  }

  List<Map<String,dynamic>> _filter(List<Map<String,dynamic>> rows, String query, List<String> keys) {
    if (query.trim().isEmpty) return rows;
    final q=query.toLowerCase();
    return rows.where((r)=>keys.any((k)=>(r[k]?.toString()??'').toLowerCase().contains(q))).toList();
  }

  Future<void> _addTool(Map<String,dynamic> tool) async {
    final station=TextEditingController(); final qty=TextEditingController(text:'1'); final toolNo=TextEditingController(); final holder=TextEditingController(); final gauge=TextEditingController(); final stickout=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:Text(t('add_tool')),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        Text(tool['name']?.toString()??''),
        TextField(controller:station,decoration:InputDecoration(labelText:t('station'),hintText:t('station_hint'))),
        TextField(controller:qty,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('quantity'),hintText:t('quantity_hint'))),
        TextField(controller:toolNo,decoration:InputDecoration(labelText:t('tool_number'))),
        TextField(controller:holder,decoration:InputDecoration(labelText:t('holder_ref'))),
        TextField(controller:gauge,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('gauge_length'))),
        TextField(controller:stickout,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('stickout'))),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(t('cancel'))),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(t('add')))]));
    if(ok==true && station.text.trim().isNotEmpty) {
      await _repo.addToInventory(toolId:tool['id'].toString(),station:station.text.trim(),quantity:int.tryParse(qty.text)??1,toolNumber:toolNo.text.trim(),holderRef:holder.text.trim(),gaugeLengthMm:double.tryParse(gauge.text),stickoutMm:double.tryParse(stickout.text));
      await _load();
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('added'))));
    }
    station.dispose(); qty.dispose(); toolNo.dispose(); holder.dispose(); gauge.dispose(); stickout.dispose();
  }

  Future<void> _addCustomMaterial() async {
    final name=TextEditingController(), group=TextEditingController(text:'P'), standard=TextEditingController(), source=TextEditingController(), notes=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(t('add')+' · '+t('materials')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:InputDecoration(labelText:t('model'))),TextField(controller:group,decoration:InputDecoration(labelText:t('material_group'))),TextField(controller:standard,decoration:InputDecoration(labelText:t('grade'))),TextField(controller:source,decoration:InputDecoration(labelText:t('supplier_url'))),TextField(controller:notes,decoration:InputDecoration(labelText:t('notes')))])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(t('cancel'))),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(t('save')))]));
    if(ok==true && name.text.trim().isNotEmpty && standard.text.trim().isNotEmpty){await _repo.addCustomMaterial(id:'custom_mat_${DateTime.now().microsecondsSinceEpoch}',name:name.text.trim(),group:group.text.trim(),standard:standard.text.trim(),sourceUrl:source.text.trim().isEmpty?null:source.text.trim(),notes:notes.text.trim());await _load();}
    name.dispose();group.dispose();standard.dispose();source.dispose();notes.dispose();
  }

  Future<void> _addCustomMachine() async {
    final maker = TextEditingController();
    final model = TextEditingController();
    final controller = TextEditingController();
    final tech = TextEditingController(text: 'turning');
    final axes = TextEditingController(text: 'X,Z');
    final source = TextEditingController();
    final notes = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${t('add')} · ${t('machine')}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: maker, decoration: InputDecoration(labelText: t('manufacturer'))),
              TextField(controller: model, decoration: InputDecoration(labelText: t('model'))),
              TextField(controller: controller, decoration: InputDecoration(labelText: t('controller'))),
              TextField(controller: tech, decoration: InputDecoration(labelText: '${t('tech')} (${t('comma_separated')})')),
              TextField(controller: axes, decoration: InputDecoration(labelText: '${t('axes')} (X,Y,Z,A,B,C)')),
              TextField(controller: source, decoration: InputDecoration(labelText: t('oem_url'))),
              TextField(controller: notes, decoration: InputDecoration(labelText: t('notes'))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok == true && maker.text.trim().isNotEmpty && model.text.trim().isNotEmpty && controller.text.trim().isNotEmpty) {
      await _repo.addCustomMachine(
        id: 'custom_machine_${DateTime.now().microsecondsSinceEpoch}',
        manufacturer: maker.text.trim(),
        model: model.text.trim(),
        controller: controller.text.trim(),
        technology: tech.text.trim(),
        axes: axes.text.trim(),
        sourceUrl: source.text.trim().isEmpty ? null : source.text.trim(),
        notes: notes.text.trim(),
      );
      await _load();
    }
    maker.dispose();
    model.dispose();
    controller.dispose();
    tech.dispose();
    axes.dispose();
    source.dispose();
    notes.dispose();
  }

  Future<void> _addCustomTool() async {
    final name = TextEditingController();
    final category = TextEditingController(text: 'milling');
    final process = TextEditingController(text: 'milling');
    final maker = TextEditingController();
    final sku = TextEditingController();
    final source = TextEditingController();
    final notes = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${t('add')} · ${t('tools')}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: InputDecoration(labelText: t('model'))),
              TextField(controller: category, decoration: InputDecoration(labelText: t('tool_type'))),
              TextField(controller: process, decoration: InputDecoration(labelText: t('process'))),
              TextField(controller: maker, decoration: InputDecoration(labelText: t('manufacturer'))),
              TextField(controller: sku, decoration: InputDecoration(labelText: t('sku'))),
              TextField(controller: source, decoration: InputDecoration(labelText: t('supplier_url'))),
              TextField(controller: notes, decoration: InputDecoration(labelText: t('notes'))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty && maker.text.trim().isNotEmpty) {
      await _repo.addCustomTool(
        id: 'custom_tool_${DateTime.now().microsecondsSinceEpoch}',
        name: name.text.trim(),
        category: category.text.trim(),
        process: process.text.trim(),
        manufacturer: maker.text.trim(),
        sku: sku.text.trim().isEmpty ? null : sku.text.trim(),
        sourceUrl: source.text.trim().isEmpty ? null : source.text.trim(),
        notes: notes.text.trim(),
      );
      await _load();
    }
    name.dispose();
    category.dispose();
    process.dispose();
    maker.dispose();
    sku.dispose();
    source.dispose();
    notes.dispose();
  }

  Future<void> _export() async {
    final material=_materials.where((m)=>m['id']==_materialId).firstOrNull;
    final machine=_machines.where((m)=>m['id']==_machineId).firstOrNull;
    final path=await SetupExportService.exportSetup(payload:{
      'language':AppLocaleController.instance.languageCode,
      'material':material,
      'machine':machine,
      'tool_inventory':_inventory,
      'export_scope':'setup_sheet_only',
      'nc_generation_allowed':false,
    });
    if(!mounted) return;
    if(path!=null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${t('setup_exported')} $path')));
  }

  @override
  Widget build(BuildContext context) {
    if(_loading) return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const CircularProgressIndicator(),const SizedBox(height:12),Text(t('catalog_loading'))]));
    if(_error!=null) return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(t('catalog_error')),Text(_error!,maxLines:4,overflow:TextOverflow.ellipsis),FilledButton(onPressed:_load,child:Text(t('refresh')))])));
    final materialOptions=_filter(_materials,_materialSearch.text,['name','id','standards','group']);
    final machineOptions=_filter(_machines,_machineSearch.text,['manufacturer','model','controller','id']);
    final toolOptions=_filter(_tools,_toolSearch.text,['name','manufacturer','family','process','category']);
    final selectedMaterial=_materials.where((m)=>m['id']==_materialId).firstOrNull;
    final selectedMachine=_machines.where((m)=>m['id']==_machineId).firstOrNull;
    return ListView(padding:const EdgeInsets.all(16),children:[
      Text(t('setup_title'),style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:8),
      Text(t('catalog_note')),
      const SizedBox(height:16),
      _section(t('materials'),Icons.layers_outlined,children:[
        TextField(controller:_materialSearch,decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:t('search_material')),onChanged:(_)=>setState(()=>_materialId=null)),
        const SizedBox(height:8),
        DropdownButtonFormField<String>(value:_materialId, isExpanded:true, decoration:InputDecoration(labelText:t('select_material')),
          items:materialOptions.map((m)=>DropdownMenuItem(value:m['id'].toString(),child:Text('${m['name']} · ${m['standards']}',overflow:TextOverflow.ellipsis))).toList(),
          onChanged:(v){setState(()=>_materialId=v);if(v!=null)_repo.setSetting('selected_material',v);}),
        Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:_addCustomMaterial,icon:const Icon(Icons.add),label:Text(t('add')+' · '+t('materials')))),
        if(selectedMaterial!=null) ...[
          const SizedBox(height:8),_kv(t('material_group'),selectedMaterial['group']),_kv(t('grade'),selectedMaterial['standards']),_kv(t('notes'),selectedMaterial['notes']),
          Text(t('no_auto_cutting'),style:Theme.of(context).textTheme.bodySmall),
        ]
      ]),
      _section(t('machine'),Icons.precision_manufacturing_outlined,children:[
        TextField(controller:_machineSearch,decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:t('search_machine')),onChanged:(_)=>setState(()=>_machineId=null)),
        const SizedBox(height:8),
        DropdownButtonFormField<String>(value:_machineId,isExpanded:true,decoration:InputDecoration(labelText:t('select_machine')),
          items:machineOptions.map((m)=>DropdownMenuItem(value:m['id'].toString(),child:Text('${m['manufacturer']} ${m['model']} · ${m['controller']}',overflow:TextOverflow.ellipsis))).toList(),
          onChanged:(v){setState(()=>_machineId=v);if(v!=null)_repo.setSetting('selected_machine',v);}),
        Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:_addCustomMachine,icon:const Icon(Icons.add),label:Text(t('add')+' · '+t('machine')))),
        if(selectedMachine!=null) ...[
          const SizedBox(height:8),_kv(t('controller'),selectedMachine['controller']),_kv(t('axes'),(selectedMachine['axes'] as List).join(', ')),
          _kv(t('status'), selectedMachine['support_status']=='integrated_limited'?t('integrated_limited'):selectedMachine['support_status']=='adapter_required'?t('adapter_required'):t('machine_specific')),Text(selectedMachine['notes']??'',style:Theme.of(context).textTheme.bodySmall),
          Text(t('no_generic_fallback'),style:const TextStyle(color:Colors.orangeAccent)),
        ]
      ]),
      _section(t('tool_magazine'),Icons.construction_outlined,children:[
        TextField(controller:_toolSearch,decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:t('search_tool')),onChanged:(_)=>setState((){})),
        const SizedBox(height:8),
        ...toolOptions.take(12).map((tool)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(tool['name']),subtitle:Text('${tool['category']} · ${tool['process']} · ${tool['manufacturer']}'),trailing:IconButton(tooltip:t('add_tool'),icon:const Icon(Icons.add_circle_outline),onPressed:()=>_addTool(tool)))),
        Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:_addCustomTool,icon:const Icon(Icons.add),label:Text(t('add')+' · '+t('tools')))),
        const Divider(),Text(t('inventory'),style:Theme.of(context).textTheme.titleMedium),
        if(_inventory.isEmpty) Text(t('no_tools')),
        ..._inventory.map((item)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(item['name']??item['tool_id']),subtitle:Text('${t('station')}: ${item['station']} · ${t('quantity')}: ${item['quantity']} · ${item['tool_number']??''} · ${item['holder_ref']??''}'),trailing:IconButton(tooltip:t('remove'),icon:const Icon(Icons.delete_outline),onPressed:()async{await _repo.removeFromInventory(item['inventory_id'].toString());await _load();}))),
      ]),
      const SizedBox(height:8),
      Card(color:Theme.of(context).colorScheme.surfaceContainerHighest,child:Padding(padding:const EdgeInsets.all(12),child:Text(t('usb_warning')))),
      FilledButton.icon(onPressed:_export,icon:const Icon(Icons.usb),label:Text(t('export_setup'))),
      const SizedBox(height:12),
      Text('${t('catalog_sources')}: ${t('manufacturer_catalog')}',style:Theme.of(context).textTheme.bodySmall),
    ]);
  }

  Widget _section(String title,IconData icon,{required List<Widget> children})=>Card(margin:const EdgeInsets.only(top:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon),const SizedBox(width:8),Text(title,style:Theme.of(context).textTheme.titleLarge)]),const SizedBox(height:12),...children])));
  Widget _kv(String label,Object? value)=>Padding(padding:const EdgeInsets.symmetric(vertical:3),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[SizedBox(width:130,child:Text(label,style:Theme.of(context).textTheme.labelMedium)),Expanded(child:Text(value?.toString()??'—'))]));
}

extension _FirstOrNull<T> on Iterable<T> { T? get firstOrNull => isEmpty ? null : first; }
