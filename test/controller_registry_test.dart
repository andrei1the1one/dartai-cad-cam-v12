import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('stage 2.2 controller registry has unique IDs and provenance', () async {
    final raw = jsonDecode(await rootBundle.loadString(
      'assets/catalogs/controller_catalog_stage22.json',
    )) as Map<String, dynamic>;
    final controllers = raw['controllers'] as List;
    final ids = controllers.map((e) => (e as Map)['id']).toList();
    expect(ids.toSet().length, ids.length);
    expect(controllers.length, greaterThanOrEqualTo(40));
    for (final item in controllers) {
      final c = item as Map;
      expect(c['postprocessor_requirements'], isA<List>());
      expect((c['postprocessor_requirements'] as List).length, greaterThanOrEqualTo(5));
      expect(c['machine_builder_dependency'], 'high');
    }
    expect((raw['counts'] as Map)['machine_verified_pairs'], 0);
    expect((raw['counts'] as Map)['machine_verified_posts'], 0);
  });

  test('registry policy blocks machine safety inference', () async {
    final raw = jsonDecode(await rootBundle.loadString(
      'assets/catalogs/controller_catalog_stage22.json',
    )) as Map<String, dynamic>;
    expect((raw['policy'] as String).toLowerCase(), contains('not machine definitions'));
    expect((raw['policy'] as String).toLowerCase(), contains('fail closed'));
  });
}
