import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/dedicated_turning_post_v3_3.dart';

Nc33DialectProfile profile(String id) => Nc33DialectProfile(
      machineId: id,
      machine: id,
      controller: 'Preview controller mapping',
      axes: const {
        'X': Nc33AxisProfile(enabled: true, min: -250, max: 250),
        'Y': Nc33AxisProfile(enabled: false),
        'Z': Nc33AxisProfile(enabled: true, min: -500, max: 500),
        'C': Nc33AxisProfile(enabled: false),
      },
      codeMap: const {
        'rapid': 'G00',
        'linear': 'G01',
        'spindle_cw': 'M03',
        'spindle_stop': 'M05',
        'coolant_on': 'M08',
        'coolant_off': 'M09',
        'program_end': 'M30',
      },
      startupBlocks: const ['G21 G18 G40 G80 G99', 'G90'],
      workOffsets: const ['G54'],
      maxRpm: 5000,
      maxFeed: 5000,
    );

void main() {
  test('Haas adapter emits restricted X/Z preview', () {
    final result = HaasDs30yPostV33(profile('haas_ds30y')).generatePreview(
      programNumber: '3301',
      moves: const [
        Nc33Move(rapid: true, axes: {'X': 40, 'Z': 2}),
        Nc33Move(rapid: false, axes: {'X': 30, 'Z': -20}, feed: 0.2),
      ],
    );
    expect(result.program, contains('G00 X40 Z2'));
    expect(result.program, contains('G01 X30 Z-20 F0.2'));
    expect(result.productionExportAllowed, isFalse);
  });

  test('Victor adapter rejects a Haas profile', () {
    expect(() => VictorVturnA26yPostV33(profile('haas_ds30y')), throwsArgumentError);
  });

  test('Y axis remains blocked until exact limits are confirmed', () {
    expect(
      () => HaasDs30yPostV33(profile('haas_ds30y')).generatePreview(
        programNumber: '1',
        moves: const [Nc33Move(rapid: true, axes: {'Y': 10})],
      ),
      throwsArgumentError,
    );
  });

  test('C axis requires dedicated OEM indexing operation', () {
    expect(
      () => HaasDs30yPostV33(profile('haas_ds30y')).generatePreview(
        programNumber: '1',
        moves: const [Nc33Move(rapid: true, axes: {'C': 90})],
      ),
      throwsArgumentError,
    );
  });
}
