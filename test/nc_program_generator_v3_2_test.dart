import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/nc_program_generator_v3_2.dart';

void main(){
  const generator=NcProgramGeneratorV32(NcMachineProfileV32.demo);
  test('emite arce, cicluri și compensări demonstrative',(){
    final code=generator.generate(programNumber:'3201',rpm:500,operations:[
      {'type':'rapid','axes':{'X':0,'Y':0,'Z':100}},
      {'type':'linear','axes':{'X':10,'Y':0,'Z':100},'feed':120},
      {'type':'arc','direction':'ccw','plane':'G17','axes':{'X':0,'Y':10},'centerOffsets':{'I':-10,'J':0},'feed':100},
      {'type':'toolComp','side':'left','register':1},
      {'type':'toolCompCancel'},
      {'type':'toolLength','register':1},
      {'type':'drill','x':20,'y':10,'z':-12,'r':2,'feed':80},
      {'type':'peckDrill','x':30,'y':10,'z':-20,'r':2,'peck':3,'feed':60},
      {'type':'toolLengthCancel'},
    ]);
    expect(code,contains('G03')); expect(code,contains('G81')); expect(code,contains('G83')); expect(code,contains('G41 D1')); expect(code,contains('G43 H1')); expect(code,contains('G49')); expect(code,contains('M30'));
  });
  test('respinge axa dezactivată',(){
    expect(()=>generator.generate(programNumber:'3202',operations:[{'type':'rapid','axes':{'U':10}}]),throwsArgumentError);
  });
  test('respinge program cu număr invalid',(){
    expect(()=>generator.generate(programNumber:'ABC',operations:[{'type':'rapid','axes':{'X':0}}]),throwsArgumentError);
  });
}
