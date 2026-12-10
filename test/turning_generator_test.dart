import 'package:dartai_cad_cam/models/cutting_data.dart';
import 'package:dartai_cad_cam/models/machine_profile.dart';
import 'package:dartai_cad_cam/models/turning_part.dart';
import 'package:dartai_cad_cam/services/toolpath.dart';
import 'package:dartai_cad_cam/services/turning_generator.dart';
import 'package:flutter_test/flutter_test.dart';

TurningPart samplePart({ThreadSpec? thread, bool partOff = false}) =>
    TurningPart(
      name: 'Arbore test',
      material: 'C45',
      stockDiameter: 50,
      totalLength: 60,
      profile: const [
        ProfilePoint(28, 0),
        ProfilePoint(30, -1),
        ProfilePoint(30, -40),
        ProfilePoint(50, -40),
        ProfilePoint(50, -60),
      ],
      thread: thread,
      partOff: partOff,
    );

void main() {
  group('validare piesă', () {
    test('piesa de test este validă', () {
      expect(samplePart().validate(), isEmpty);
    });

    test('refuză diametru care scade (degajare)', () {
      const part = TurningPart(
        name: 'x',
        material: '',
        stockDiameter: 50,
        totalLength: 60,
        profile: [
          ProfilePoint(30, 0),
          ProfilePoint(40, -20),
          ProfilePoint(30, -30),
        ],
      );
      expect(part.validate(), isNotEmpty);
    });

    test('refuză primul punct în afara feței și Z pozitiv', () {
      const part = TurningPart(
        name: 'x',
        material: '',
        stockDiameter: 50,
        totalLength: 60,
        profile: [ProfilePoint(30, -5), ProfilePoint(30, 3)],
      );
      expect(part.validate().length, greaterThanOrEqualTo(2));
    });

    test('filetul trebuie să fie pe cilindru de același diametru', () {
      final bad = samplePart(
        thread: const ThreadSpec(
            majorDiameter: 36, pitch: 1.5, length: 20, startZ: -5),
      );
      expect(bad.validate(), isNotEmpty);
      final good = samplePart(
        thread: const ThreadSpec(
            majorDiameter: 30, pitch: 1.5, length: 20, startZ: -5),
      );
      expect(good.validate(), isEmpty);
    });
  });

  group('generator Haas', () {
    final gen = TurningGenerator(postProcessorFor(MachineId.haasDs30y));
    final result = gen.generate(samplePart(), const CuttingData());
    final code = result.code;

    test('structură program', () {
      expect(code.startsWith('%\nO1000 (ARBORE TEST C45)\n'), isTrue);
      expect(code.endsWith('M30\n%\n'), isTrue);
      expect(code, contains('T0101 (DEGROSARE)'));
      expect(code, contains('T0202 (FINISARE)'));
      expect(code, isNot(contains('G76')));
      expect(code, isNot(contains('G41')));
      expect(code, isNot(contains('G42')));
    });

    test('degroșare: trepte regulate și platoul de 30.6', () {
      expect(code, contains('G00 X46.0 Z2.0'));
      expect(code, contains('G00 X30.6 Z2.0'));
      expect(code, contains('G01 Z-40.0 F0.25'));
      expect(code, isNot(contains('G01 Z-39.7 F0.25')));
      expect(code, isNot(contains('X28.6')));
    });

    test('adaosul radial nu deplasează capătul trecerii pe Z', () {
      final generator = TurningGenerator(postProcessorFor(MachineId.haasDs30y));
      final smallAllowance = generator.generate(
        samplePart(),
        const CuttingData(allowance: 0.1),
      ).code;
      final largeAllowance = generator.generate(
        samplePart(),
        const CuttingData(allowance: 0.5),
      ).code;

      // La profilul de test, treapta este la Z-40. Adaosul modifică X,
      // nu coordonata Z a umărului.
      expect(smallAllowance, contains('G01 Z-40.0 F0.25'));
      expect(largeAllowance, contains('G01 Z-40.0 F0.25'));
      expect(smallAllowance, isNot(contains('G01 Z-39.9 F0.25')));
      expect(largeAllowance, isNot(contains('G01 Z-39.5 F0.25')));
    });

    test('finisare urmează profilul', () {
      expect(code, contains('G01 Z0.0 F0.1'));
      expect(code, contains('G01 X30.0 Z-1.0 F0.1'));
      expect(code, contains('G01 X50.0 Z-60.0 F0.1'));
    });

    test('avertismente prezente', () {
      expect(result.warnings, isNotEmpty);
    });
  });

  group('generator Victor', () {
    test('filet și retezare', () {
      final gen = TurningGenerator(postProcessorFor(MachineId.victorVturnA26y));
      final code = gen
          .generate(
            samplePart(
              thread: const ThreadSpec(
                  majorDiameter: 30, pitch: 1.5, length: 20, startZ: -5),
              partOff: true,
            ),
            const CuttingData(),
          )
          .code;
      expect(code, contains('G76P040060Q200R100'));
      expect(code, contains('G76X28.16Z-25.'));
      expect(code, contains('T0303(FILETARE)'));
      expect(code, contains('T0404(RETEZARE)'));
      expect(code, contains('G0G28U0'));
      expect(code.endsWith('M30\n%\n'), isTrue);
    });
  });

  group('validare date tehnologice', () {
    test('refuză avans NaN și turație maximă zero', () {
      const bad = CuttingData(roughFeed: double.nan, maxRpm: 0);
      expect(bad.validate(), isNotEmpty);
    });

    test('refuză număr program și origine de lucru invalide', () {
      const bad = CuttingData(programNumber: '0A12', workOffset: 'G60');
      expect(bad.validate(), hasLength(2));
    });

    test('generatorul refuză date tehnologice invalide', () {
      final gen = TurningGenerator(postProcessorFor(MachineId.haasDs30y));
      expect(
        () => gen.generate(samplePart(), const CuttingData(roughFeed: 0)),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  test('generatorul refuză piesă invalidă', () {
    final gen = TurningGenerator(postProcessorFor(MachineId.haasDs30y));
    const bad = TurningPart(
      name: 'x',
      material: '',
      stockDiameter: 50,
      totalLength: 60,
      profile: [ProfilePoint(30, 0)],
    );
    expect(() => gen.generate(bad, const CuttingData()),
        throwsA(isA<ArgumentError>()));
  });

  test('previzualizare: segmente din cod', () {
    final segs = parseToolpath(
        'G00 X50.0 Z2.0\nG01 Z-10.0 F0.2\nG00 G53 X0.\nG01 X30.0 F0.2\n');
    expect(segs.length, 1);
    expect(segs.first.rapid, isFalse);
    expect(segs.first.z1, -10.0);
  });
}
