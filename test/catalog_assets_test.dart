import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('starter catalogs load and have unique IDs', () async {
    final materials = jsonDecode(await rootBundle.loadString('assets/catalogs/materials.json')) as Map<String, dynamic>;
    final tools = jsonDecode(await rootBundle.loadString('assets/catalogs/tools.json')) as Map<String, dynamic>;
    final machines = jsonDecode(await rootBundle.loadString('assets/catalogs/machines.json')) as Map<String, dynamic>;
    for (final catalog in [materials, tools, machines]) {
      final rows = catalog.values.firstWhere((v) => v is List) as List;
      final ids = rows.map((r) => (r as Map)['id']).toList();
      expect(ids.toSet().length, ids.length);
    }
    expect((materials['materials'] as List).length, greaterThanOrEqualTo(40));
    expect((tools['tools'] as List).length, greaterThanOrEqualTo(30));
    expect((machines['machines'] as List).length, greaterThanOrEqualTo(20));
  });

  test('starter catalog does not invent cutting data', () async {
    final materials = jsonDecode(await rootBundle.loadString('assets/catalogs/materials.json')) as Map<String, dynamic>;
    for (final row in materials['materials'] as List) {
      expect(row['cutting_data_status'], 'not_provided');
    }
  });
}
