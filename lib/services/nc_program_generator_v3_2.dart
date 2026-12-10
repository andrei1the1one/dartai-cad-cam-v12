/// Profile-driven NC preview engine. This is not a certified OEM postprocessor.
import 'dart:math' as math;
class NcAxisV32 {
  const NcAxisV32(this.enabled, this.min, this.max);
  final bool enabled;
  final double min, max;
}

class NcMachineProfileV32 {
  const NcMachineProfileV32({required this.machine, required this.controller, required this.axes, required this.codes, this.maxRpm = 6000, this.maxFeed = 5000, this.productionReleased = false});
  final String machine, controller;
  final Map<String,NcAxisV32> axes;
  final Map<String,String> codes;
  final double maxRpm, maxFeed;
  final bool productionReleased;
  static const demo = NcMachineProfileV32(
    machine: 'Profil multi-axă demonstrativ',
    controller: 'ISO/FANUC-style demo — necalificat OEM',
    maxRpm: 6000, maxFeed: 5000,
    axes: {
      'X':NcAxisV32(true,-500,500),'Y':NcAxisV32(true,-300,300),'Z':NcAxisV32(true,-800,800),
      'A':NcAxisV32(true,-360,360),'B':NcAxisV32(true,-120,120),'C':NcAxisV32(true,-360,360),
      'U':NcAxisV32(false,-500,500),'V':NcAxisV32(false,-500,500),'W':NcAxisV32(false,-800,800),
    },
    codes: {
      'rapid':'G00','linear':'G01','arc_cw':'G02','arc_ccw':'G03','plane_xy':'G17','plane_xz':'G18','plane_yz':'G19',
      'units_mm':'G21','absolute':'G90','feed_mode':'G94','cancel_comp':'G40','cycle_cancel':'G80',
      'spindle_cw':'M03','spindle_stop':'M05','coolant_on':'M08','coolant_off':'M09','program_end':'M30',
      'tool_comp_left':'G41','tool_comp_right':'G42','tool_comp_cancel':'G40','tool_length_on':'G43','tool_length_cancel':'G49',
      'drill_cycle':'G81','peck_drill_cycle':'G83',
    },
  );
}

class NcProgramGeneratorV32 {
  const NcProgramGeneratorV32(this.profile);
  final NcMachineProfileV32 profile;
  static const _planes = {'G17':['X','Y','I','J'],'G18':['X','Z','I','K'],'G19':['Y','Z','J','K']};
  String _fmt(num n) => n.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  String _code(String key) => profile.codes[key] ?? (throw ArgumentError('Comanda $key nu este mapată.'));
  String _axis(String axis, num value) {
    final a=axis.toUpperCase(); final p=profile.axes[a];
    if(p==null || !p.enabled) throw ArgumentError('Axa $a nu este activată în profil.');
    if(!value.isFinite || value<p.min || value>p.max) throw ArgumentError('Limita axei $a depășită.');
    return '$a${_fmt(value)}';
  }
  String _coords(Map<String,num> coords) {
    if(coords.isEmpty) throw ArgumentError('Mișcare fără coordonate.');
    return coords.entries.map((e)=>_axis(e.key,e.value)).join(' ');
  }
  String generate({required String programNumber, required List<Map<String,dynamic>> operations, int tool=1, double rpm=500, String workOffset='G54', bool coolant=true}) {
    if(!RegExp(r'^\d{1,5}$').hasMatch(programNumber)) throw ArgumentError('Număr O invalid.');
    if(operations.isEmpty || tool<1 || tool>999 || rpm<=0 || rpm>profile.maxRpm) throw ArgumentError('Parametri program invalizi.');
    if(!const ['G54','G55','G56','G57','G58','G59'].contains(workOffset)) throw ArgumentError('Origine de lucru invalidă.');
    final out=<String>['%','O$programNumber (DARTAI V3.2 PREVIEW)','${_code('units_mm')} ${_code('absolute')} ${_code('plane_xy')} ${_code('feed_mode')} ${_code('cancel_comp')} ${_code('cycle_cancel')}',workOffset,'T${tool.toString().padLeft(2,'0')}','S${rpm.round()} ${_code('spindle_cw')}',if(coolant)_code('coolant_on')];
    final current=<String,num>{};
    for(final op in operations) {
      final type=op['type'];
      if(type=='rapid' || type=='linear') {
        final coords=Map<String,num>.from(op['axes'] as Map); final words=_coords(coords);
        if(type=='rapid') out.add('${_code('rapid')} $words');
        else { final f=(op['feed'] as num?)?.toDouble() ?? 0; if(f<=0 || f>profile.maxFeed) throw ArgumentError('Avans invalid.'); out.add('${_code('linear')} $words F${_fmt(f)}'); }
        current.addAll(coords);
      } else if(type=='arc') {
        final plane=(op['plane'] as String? ?? 'G17').toUpperCase(); final spec=_planes[plane];
        if(spec==null) throw ArgumentError('Plan arc invalid.');
        final end=Map<String,num>.from(op['axes'] as Map); final center=Map<String,num>.from(op['centerOffsets'] as Map);
        final u=spec[0]!,v=spec[1]!,iu=spec[2]!,iv=spec[3]!;
        if(!current.containsKey(u)||!current.containsKey(v)||!end.containsKey(u)||!end.containsKey(v)||!center.containsKey(iu)||!center.containsKey(iv)) throw ArgumentError('Arc incomplet sau fără poziție inițială.');
        final ru=center[iu]!,rv=center[iv]!; final r0=math.sqrt(ru*ru+rv*rv); final du=end[u]!-current[u]!-ru,dv=end[v]!-current[v]!-rv; final r1=math.sqrt(du*du+dv*dv);
        if(r0==0 || (r0-r1).abs()>0.02) throw ArgumentError('Geometrie arc invalidă: raze diferite.');
        final f=(op['feed'] as num?)?.toDouble()??0; if(f<=0||f>profile.maxFeed) throw ArgumentError('Avans arc invalid.');
        out.add(_code(plane=='G17'?'plane_xy':plane=='G18'?'plane_xz':'plane_yz'));
        out.add('${_code(op['direction']=='cw'?'arc_cw':'arc_ccw')} ${_coords(end)} $iu${_fmt(ru)} $iv${_fmt(rv)} F${_fmt(f)}'); current.addAll(end);
      } else if(type=='drill' || type=='peckDrill') {
        final x=op['x'] as num,z=op['z'] as num,r=op['r'] as num,f=op['feed'] as num,y=(op['y'] as num?)??0;
        if(f<=0||f>profile.maxFeed) throw ArgumentError('Avans găurire invalid.');
        final words=<String>[_axis('X',x)]; if(profile.axes['Y']?.enabled==true) words.add(_axis('Y',y)); words.addAll([_axis('Z',z),'R${_axis('Z',r).substring(1)}']); out.add(_code('plane_xy'));
        if(type=='peckDrill'){final q=op['peck'] as num;if(q<=0)throw ArgumentError('Q trebuie să fie pozitiv.');words.add('Q${_fmt(q)}');}
        words.add('F${_fmt(f)}'); out.add('${_code(type=='drill'?'drill_cycle':'peck_drill_cycle')} ${words.join(' ')}'); out.add(_code('cycle_cancel'));
      } else if(type=='toolComp') { final side=op['side']; final d=op['register'] as int; if(d<1||d>999)throw ArgumentError('Registru D invalid.'); out.add('${_code(side=='left'?'tool_comp_left':'tool_comp_right')} D$d');
      } else if(type=='toolCompCancel') out.add(_code('tool_comp_cancel'));
      else if(type=='toolLength') {final h=op['register'] as int;if(h<1||h>999)throw ArgumentError('Registru H invalid.');out.add('${_code('tool_length_on')} H$h');}
      else if(type=='toolLengthCancel') out.add(_code('tool_length_cancel'));
      else throw ArgumentError('Operație necunoscută: $type');
    }
    if(coolant)out.add(_code('coolant_off'));out.addAll([_code('spindle_stop'),_code('program_end'),'%']);return '${out.join('\n')}\n';
  }
}
