import 'package:flutter/material.dart';
import '../services/nc_program_generator_v3_2.dart';

class NcProgramScreen extends StatefulWidget {
  const NcProgramScreen({super.key});
  @override
  State<NcProgramScreen> createState() => _NcProgramScreenState();
}

class _NcProgramScreenState extends State<NcProgramScreen> {
  final _program=TextEditingController(text:'3201');
  final _rpm=TextEditingController(text:'500');
  final _feed=TextEditingController(text:'120');
  final _generator=const NcProgramGeneratorV32(NcMachineProfileV32.demo);
  final Map<String,bool> _axes={'X':true,'Y':true,'Z':true,'A':true,'B':true,'C':true,'U':false,'V':false,'W':false};
  String? _code,_error;
  @override void dispose(){_program.dispose();_rpm.dispose();_feed.dispose();super.dispose();}
  void _generate(){
    try {
      final active=_axes.entries.where((e)=>e.value).map((e)=>e.key).toSet();
      if(!active.containsAll({'X','Y','Z'})) throw ArgumentError('Demonstrația cu arc și găurire necesită X, Y și Z active.');
      final finalAxes=<String,num>{'X':0,'Y':0,'Z':100};
      for(final a in ['A','B','C']){if(active.contains(a))finalAxes[a]=0;}
      final f=double.parse(_feed.text.replaceAll(',','.'));
      final rpm=double.parse(_rpm.text.replaceAll(',','.'));
      final operations=<Map<String,dynamic>>[
        {'type':'rapid','axes':{'X':0,'Y':0,'Z':100}},
        {'type':'linear','axes':{'X':10,'Y':0,'Z':100},'feed':f},
        {'type':'arc','direction':'ccw','plane':'G17','axes':{'X':0,'Y':10},'centerOffsets':{'I':-10,'J':0},'feed':f},
        {'type':'toolComp','side':'left','register':1},
        {'type':'linear','axes':{'X':-10,'Y':0},'feed':f},
        {'type':'toolCompCancel'},
        {'type':'toolLength','register':1},
        {'type':'drill','x':20,'y':10,'z':-12,'r':2,'feed':f},
        {'type':'peckDrill','x':30,'y':10,'z':-20,'r':2,'peck':3,'feed':f},
        {'type':'toolLengthCancel'},
        {'type':'rapid','axes':finalAxes},
      ];
      final result=_generator.generate(programNumber:_program.text.trim(),operations:operations,rpm:rpm);
      setState((){_code=result;_error=null;});
    } catch(e){setState(()=>_error=e.toString());}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Generator NC v3.2')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Generator NC – arce, cicluri și compensări',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),const Text('Profil demonstrativ ISO/FANUC-style, necalificat OEM. Axe liniare X/Y/Z/U/V/W și rotative A/B/C.'),
        const SizedBox(height:12),const Text('Axe disponibile'),
        Wrap(spacing:8,runSpacing:4,children:_axes.keys.map((a)=>FilterChip(label:Text(a),selected:_axes[a]!,onSelected:(v)=>setState(()=>_axes[a]=v))).toList()),
        TextField(controller:_program,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Număr program O')),
        TextField(controller:_rpm,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Turație S (rpm)')),
        TextField(controller:_feed,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Avans F (mm/min)')),
        const SizedBox(height:12),FilledButton.icon(onPressed:_generate,icon:const Icon(Icons.code),label:const Text('Generează program G/M')),
      ]))),
      if(_error!=null)Padding(padding:const EdgeInsets.all(8),child:Text(_error!,style:TextStyle(color:Theme.of(context).colorScheme.error))),
      if(_code!=null)...[
        const Card(child:Padding(padding:EdgeInsets.all(12),child:Text('PREVIEW NUMAI. Nu executa programul pe utilaj. Verificarea pe controlerul și mașina exactă este obligatorie.',style:TextStyle(fontWeight:FontWeight.bold)))),
        SelectableText(_code!,style:const TextStyle(fontFamily:'monospace',fontSize:12)),
        OutlinedButton.icon(onPressed:()=>showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('Export producție blocat'),content:const Text('Profilul demonstrativ nu este calificat. Este necesar postprocesor OEM validat, documentație, simulare și aprobare operator.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Închide'))])),icon:const Icon(Icons.lock),label:const Text('Export producție blocat')),
      ],
      const SizedBox(height:12),
      const Text('Funcții demonstrative: G00/G01, G02/G03, G17/G18/G19, G81/G83/G80, G41/G42/G40, G43/G49, M03/M05/M08/M09/M30. Mapările diferă între controlere și pot necesita parametri suplimentari.'),
    ]),
  );
}
