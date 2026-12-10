import 'package:dartai_cad_cam/services/haas_ds30y_post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('numere în format Haas', () {
    expect(HaasDs30yPostProcessor.fmt(110), '110.0');
    expect(HaasDs30yPostProcessor.fmt(96.5), '96.5');
    expect(HaasDs30yPostProcessor.fmt(90.515), '90.515');
    expect(HaasDs30yPostProcessor.fmt(-0.0), '0.0');
  });

  test('schimb de sculă și viteză ca în O25465', () {
    final post = HaasDs30yPostProcessor();
    expect(post.toolChange(tool: 2, offset: 2, comment: 'FATA DREAPTA'),
        'T0202 (FATA DREAPTA)\nG54\nG00 G18 G40 G80 G99\n');
    expect(post.constantSurfaceSpeed(surfaceSpeedMPerMin: 300, maxRpm: 1000),
        'G50 S1000\nG96 S300 M3\n');
    expect(post.constantRpm(rpm: 1000), 'G97 S1000 M03\n');
  });

  test('mișcări', () {
    final post = HaasDs30yPostProcessor();
    expect(post.rapid(x: 110, z: 10), 'G00 X110.0 Z10.0\n');
    expect(post.linear(x: 96.5, feed: 0.8), 'G01 X96.5 F0.8\n');
    expect(post.linear(z: -29.9, feed: 0.3), 'G01 Z-29.9 F0.3\n');
  });

  test('filet G76 într-un bloc', () {
    final post = HaasDs30yPostProcessor();
    expect(
      post.threadCycle(
          endX: 76, endZ: -29.5, pitch: 2, threadDepth: 1, firstCut: 0.2),
      'M24\nG76 X76.0 Z-29.5 K1.0 D0.2 A60 P1 F2.0\n',
    );
  });

  test('retragere folosește decalajul activ (G55)', () {
    final post = HaasDs30yPostProcessor();
    post.toolChange(tool: 10, offset: 60, workOffset: 'G55');
    expect(post.retractToSafe(), 'G00 G53 X0.0\nG00 G55 Z300.0\n');
  });

  test('antet și final', () {
    final post = HaasDs30yPostProcessor();
    expect(post.programStart(programNumber: '25465', comment: 'TEST'),
        '%\nO25465 (TEST)\n');
    expect(post.programEnd(), 'M30\n%\n');
  });
}
