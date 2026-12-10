import 'package:dartai_cad_cam/services/victor_fanuc_post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final post = VictorFanucPostProcessor();

  test('numere în format Fanuc', () {
    expect(VictorFanucPostProcessor.fmt(50), '50.');
    expect(VictorFanucPostProcessor.fmt(-0.8), '-0.8');
    expect(VictorFanucPostProcessor.fmt(0.201), '0.201');
    expect(VictorFanucPostProcessor.fmt(-0.0), '0.');
  });

  test('schimb de sculă ca în O20300', () {
    expect(post.toolChange(tool: 10, offset: 10, comment: 'FATA DREAPTA'),
        'T1010(FATA DREAPTA)\nG54\n');
    expect(post.toolChange(tool: 12, offset: 12, workOffset: 'G55'),
        'T1212\nG55\n');
  });

  test('viteză de așchiere și retragere', () {
    expect(post.constantSurfaceSpeed(surfaceSpeedMPerMin: 140, maxRpm: 1400),
        'G50S1400\nG96S140M3\n');
    expect(post.retractToSafe(), 'G0G28U0\nG0G53Z-300.\n');
  });

  test('mișcări', () {
    expect(post.rapid(x: 50, z: 3), 'G00X50.Z3.\n');
    expect(post.linear(x: -1.6, feed: 0.2), 'G01X-1.6F0.2\n');
    expect(post.linear(z: -91.5, feed: 0.24), 'G01Z-91.5F0.24\n');
  });

  test('filet G76 ca în O20300', () {
    expect(
      post.threadCycle(
          endX: 21, endZ: -46.2, pitch: 1.5, threadDepth: 0.75, firstCut: 0.2),
      'G76P040060Q200R100\nG76X21.Z-46.2P750Q200F1.5\n',
    );
  });

  test('oprire arbore', () {
    expect(post.spindleStop(), 'M5\n');
  });

  test('antet și final', () {
    expect(post.programStart(programNumber: '20300', comment: 'TEST'),
        '%\nO20300(TEST)\n');
    expect(post.programEnd(), 'M30\n%\n');
  });
}
