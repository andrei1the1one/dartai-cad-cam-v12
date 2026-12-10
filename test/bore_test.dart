import 'package:dartai_cad_cam/models/cutting_data.dart';
import 'package:dartai_cad_cam/models/machine_profile.dart';
import 'package:dartai_cad_cam/models/turning_part.dart';
import 'package:dartai_cad_cam/services/drawing_extractor.dart';
import 'package:dartai_cad_cam/services/toolpath.dart';
import 'package:dartai_cad_cam/services/turning_generator.dart';
import 'package:flutter_test/flutter_test.dart';

TurningPart tube({BoreSpec? bore}) => TurningPart(
      name: 'Tub test',
      material: 'C45',
      stockDiameter: 50,
      totalLength: 60,
      profile: const [ProfilePoint(50, 0), ProfilePoint(50, -60)],
      bore: bore,
    );

BoreSpec plainBore({double pre = 12, InnerThreadSpec? thread}) => BoreSpec(
      preDrillDiameter: pre,
      profile: const [ProfilePoint(20, 0), ProfilePoint(20, -30)],
      thread: thread,
    );

bool anyContains(List<String> errors, String text) =>
    errors.any((e) => e.contains(text));

void main() {
  group('validare alezaj', () {
    test('alezaj cilindric valid', () {
      expect(tube(bore: plainBore()).validate(), isEmpty);
    });

    test('alezaj în trepte (Ø scade spre fund) valid', () {
      final part = tube(
        bore: const BoreSpec(
          preDrillDiameter: 12,
          profile: [
            ProfilePoint(30, 0),
            ProfilePoint(30, -10),
            ProfilePoint(20, -10),
            ProfilePoint(20, -40),
          ],
        ),
      );
      expect(part.validate(), isEmpty);
    });

    test('refuză diametru care crește spre fund', () {
      final part = tube(
        bore: const BoreSpec(
          preDrillDiameter: 12,
          profile: [
            ProfilePoint(20, 0),
            ProfilePoint(20, -10),
            ProfilePoint(25, -10),
            ProfilePoint(25, -30),
          ],
        ),
      );
      expect(anyContains(part.validate(), 'crește spre fundul'), isTrue);
    });

    test('refuză diametru sub pre-găurire', () {
      final part = tube(
        bore: const BoreSpec(
          preDrillDiameter: 12,
          profile: [ProfilePoint(10, 0), ProfilePoint(10, -20)],
        ),
      );
      expect(part.validate(), isNotEmpty);
    });

    test('refuză perete subțire', () {
      final part = tube(
        bore: const BoreSpec(
          preDrillDiameter: 12,
          profile: [ProfilePoint(49.5, 0), ProfilePoint(49.5, -20)],
        ),
      );
      expect(anyContains(part.validate(), 'perete'), isTrue);
    });

    test('refuză alezaj mai adânc decât piesa', () {
      final part = tube(
        bore: const BoreSpec(
          preDrillDiameter: 12,
          profile: [ProfilePoint(20, 0), ProfilePoint(20, -70)],
        ),
      );
      expect(anyContains(part.validate(), 'depășește lungimea'), isTrue);
    });

    test('refuză pre-găurire sub 3 mm', () {
      expect(tube(bore: plainBore(pre: 2)).validate(), isNotEmpty);
    });

    test('filet interior: trebuie să fie pe segment la Ø minor', () {
      final bad = tube(
        bore: plainBore(
          thread: const InnerThreadSpec(
              majorDiameter: 24, pitch: 2, length: 15, startZ: -2),
        ),
      );
      expect(anyContains(bad.validate(), 'segment cilindric'), isTrue);

      final good = tube(
        bore: const BoreSpec(
          preDrillDiameter: 12,
          profile: [ProfilePoint(21.835, 0), ProfilePoint(21.835, -20)],
          thread: InnerThreadSpec(
              majorDiameter: 24, pitch: 2, length: 15, startZ: -2),
        ),
      );
      expect(good.validate(), isEmpty);
    });
  });

  group('generator alezaj (Haas)', () {
    final gen = TurningGenerator(postProcessorFor(MachineId.haasDs30y));
    const cd = CuttingData();

    final threaded = tube(
      bore: const BoreSpec(
        preDrillDiameter: 12,
        profile: [ProfilePoint(21.835, 0), ProfilePoint(21.835, -20)],
        thread: InnerThreadSpec(
            majorDiameter: 24, pitch: 2, length: 15, startZ: -2),
      ),
    );

    test('fără alezaj nu apar sculele de interior', () {
      final code = gen.generate(tube(), cd).code;
      expect(code, isNot(contains('T0505')));
      expect(code, isNot(contains('T0606')));
    });

    test('scule și ordine: exterior, alezaj, filet interior', () {
      final code = gen.generate(threaded, cd).code;
      expect(code, contains('T0505 (ALEZARE)'));
      expect(code, contains('T0606 (FILET INTERIOR)'));
      expect(code.indexOf('T0202'), lessThan(code.indexOf('T0505')));
      expect(code.indexOf('T0505'), lessThan(code.indexOf('T0606')));
    });

    test('ciclul G76 interior merge spre diametrul nominal', () {
      final code = gen.generate(threaded, cd).code;
      expect(code, contains('G76 X24.0 Z-17.0 K1.083 D0.2 A60 P1 F2.0'));
    });

    test('degroșare alezaj: niveluri crescătoare, retragere spre axă', () {
      final code = gen.generate(tube(bore: plainBore()), cd).code;
      expect(code, contains('G00 X14.0 Z2.0'));
      expect(code, contains('G00 X18.0 Z2.0'));
      expect(code, contains('G00 X19.4 Z2.0'));
      expect(code, contains('G01 Z-30.0 F0.15'));
      expect(code, contains('G01 X17.4 F0.15'));
      expect(code.indexOf('G00 X14.0 Z2.0'),
          lessThan(code.indexOf('G00 X19.4 Z2.0')));
    });

    test('finisare alezaj urmărește profilul', () {
      final code = gen.generate(tube(bore: plainBore()), cd).code;
      expect(code, contains('G00 X20.0 Z2.0'));
      expect(code, contains('G01 X20.0 Z-30.0 F0.08'));
      expect(code, contains('G01 X18.0 F0.08'));
    });

    test('avertismente: pre-găurire și fund neprelucrat', () {
      final w = gen.generate(tube(bore: plainBore()), cd).warnings;
      expect(w.any((x) => x.contains('pre-găurirea')), isTrue);
      expect(w.any((x) => x.contains('Fundul alezajului')), isTrue);
    });

    test('mișcările de avans din alezaj rămân în gaură', () {
      final code = gen.generate(tube(bore: plainBore()), cd).code;
      final bore = code.substring(code.indexOf('T0505'));
      for (final s in parseToolpath(bore).where((s) => !s.rapid)) {
        expect(s.x0, inInclusiveRange(10 - 1e-6, 20 + 1e-6));
        expect(s.x1, inInclusiveRange(10 - 1e-6, 20 + 1e-6));
      }
    });

    test('refuză alezaj invalid', () {
      expect(() => gen.generate(tube(bore: plainBore(pre: 2)), cd),
          throwsArgumentError);
    });
  });

  test('date de tăiere: Vc alezare nepozitiv este respins', () {
    expect(const CuttingData(boreVc: 0).validate(), isNotEmpty);
  });

  test('extractor: citește alezaj și filet interior, fără pre-găurire', () {
    final r = DrawingExtractor.parse('''
{"part_name":"TUB","stock_diameter":95,"total_length":260,
 "profile":[{"d":95,"z":0},{"d":95,"z":-260}],
 "bore_profile":[{"d":73.835,"z":0},{"d":73.835,"z":-20},{"d":67,"z":-20},{"d":67,"z":-47}],
 "internal_thread":{"major_diameter":76,"pitch":2,"length":18,"start_z":-1},
 "notes":[],"unreadable":[]}''');
    expect(r.boreProfile.length, 4);
    expect(r.innerThread?.pitch, 2);
    expect(r.innerThread?.startZ, -1);
  });

  test('extractor: filet interior incomplet este ignorat', () {
    final r = DrawingExtractor.parse(
        '{"internal_thread":{"major_diameter":24,"pitch":null,"length":10}}');
    expect(r.innerThread, isNull);
    expect(r.boreProfile, isEmpty);
  });
}
