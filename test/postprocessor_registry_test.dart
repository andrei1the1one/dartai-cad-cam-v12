import 'package:flutter_test/flutter_test.dart';
import 'package:dartai_cad_cam/services/postprocessor_registry.dart';
import 'package:dartai_cad_cam/services/haas_ds30y_post.dart';
import 'package:dartai_cad_cam/services/victor_fanuc_post.dart';

void main() {
  test('catalogul include posturile existente Haas și Victor', () {
    expect(PostprocessorRegistry.byId('haas_ds30y')?.status,
        PostprocessorStatus.integrated);
    expect(PostprocessorRegistry.byId('victor_vturn_a26y_fanuc')?.status,
        PostprocessorStatus.integrated);
  });

  test('posturile neimplementate nu sunt declarate integrate', () {
    expect(PostprocessorRegistry.byId('siemens_840d')?.status,
        PostprocessorStatus.adapterRequired);
    expect(PostprocessorRegistry.byId('edm_wire')?.status,
        PostprocessorStatus.adapterRequired);
  });

  test('catalogul are familii pentru toate tehnologiile CNC vizate', () {
    expect(PostprocessorRegistry.all.length, greaterThanOrEqualTo(20));
  });

  test('emite doar prin postprocesoare concrete incluse', () {
    expect(PostprocessorRegistry.requireProcessor('haas_ds30y'),
        isA<HaasDs30yPostProcessor>());
    expect(PostprocessorRegistry.requireProcessor('victor_vturn_a26y_fanuc'),
        isA<VictorFanucPostProcessor>());
    expect(PostprocessorRegistry.processorFor('siemens_840d'), isNull);
    expect(() => PostprocessorRegistry.requireProcessor('unknown'),
        throwsA(isA<UnsupportedError>()));
  });
}
