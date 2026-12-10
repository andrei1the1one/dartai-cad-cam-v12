import 'package:dartai_cad_cam/services/drawing_extractor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parsează JSON și ignoră textul din jur', () {
    const text = '''Iată rezultatul:
{"part_name":"ARBORE","material":null,"stock_diameter":"50,0",
 "total_length":60,
 "profile":[{"d":30,"z":0},{"d":30,"z":-40},{"d":"x","z":1}],
 "thread":{"major_diameter":30,"pitch":1.5,"length":20,"start_z":-5},
 "notes":["Alezaj interior ignorat"],"unreadable":["toleranță lungime"]}
Sper că ajută.''';
    final r = DrawingExtractor.parse(text);
    expect(r.name, 'ARBORE');
    expect(r.material, isNull);
    expect(r.stockDiameter, 50.0);
    expect(r.profile.length, 2);
    expect(r.thread?.pitch, 1.5);
    expect(r.notes, ['Alezaj interior ignorat']);
    expect(r.unreadable.length, 1);
  });

  test('refuză răspuns fără JSON', () {
    expect(() => DrawingExtractor.parse('Nu pot citi desenul.'),
        throwsA(isA<AiException>()));
  });

  test('filet incomplet este ignorat, nu inventat', () {
    final r = DrawingExtractor.parse(
        '{"thread":{"major_diameter":30,"pitch":null,"length":10}}');
    expect(r.thread, isNull);
  });
}
