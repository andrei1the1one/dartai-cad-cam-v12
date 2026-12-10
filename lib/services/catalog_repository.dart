import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'local_database.dart';

class CatalogRepository {
  CatalogRepository._();
  static final CatalogRepository instance = CatalogRepository._();
  bool _seeded = false;

  Future<void> initialize() async {
    if (_seeded) return;
    final db = await LocalDatabase.instance.database;
    final materials = jsonDecode(await rootBundle.loadString('assets/catalogs/materials.json')) as Map<String, dynamic>;
    final tools = jsonDecode(await rootBundle.loadString('assets/catalogs/tools.json')) as Map<String, dynamic>;
    final machines = jsonDecode(await rootBundle.loadString('assets/catalogs/machines.json')) as Map<String, dynamic>;
    final globalCnc = jsonDecode(await rootBundle.loadString('assets/catalogs/global_cnc_catalog.json')) as Map<String, dynamic>;
    await db.transaction((txn) async {
      for (final item in materials['materials'] as List) {
        final row = Map<String, Object?>.from(item as Map);
        row['payload'] = jsonEncode(row);
        row.removeWhere((key, value) => key != 'id' && key != 'payload');
        await txn.insert('materials', row, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      for (final item in tools['tools'] as List) {
        final row = Map<String, Object?>.from(item as Map);
        row['payload'] = jsonEncode(row);
        row.removeWhere((key, value) => key != 'id' && key != 'payload');
        await txn.insert('tools', row, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      for (final item in machines['machines'] as List) {
        final row = Map<String, Object?>.from(item as Map);
        row['payload'] = jsonEncode(row);
        row.removeWhere((key, value) => key != 'id' && key != 'payload');
        await txn.insert('machine_catalog', row, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      for (final item in globalCnc['models'] as List) {
        final model = Map<String, dynamic>.from(item as Map);
        await txn.insert('global_machine_catalog', {'id': model['id'], 'payload': jsonEncode(model)}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
    _seeded = true;
  }

  Future<String?> setting(String key) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('app_settings', columns: ['value'], where: 'key=?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await LocalDatabase.instance.database;
    await db.insert('app_settings', {'key':key,'value':value}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> materials() async => _rows('materials');
  Future<List<Map<String, dynamic>>> tools() async => _rows('tools');
  Future<List<Map<String, dynamic>>> machines() async => _rows('machine_catalog');
  Future<List<Map<String, dynamic>>> globalMachineCatalog() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('global_machine_catalog', columns: ['payload'], orderBy: 'id');
    return rows.map((r) => jsonDecode(r['payload'] as String) as Map<String, dynamic>).toList();
  }
  Future<Map<String, dynamic>> globalCatalogSummary() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/catalogs/global_cnc_catalog.json')) as Map<String, dynamic>;
    return Map<String, dynamic>.from(raw['counts'] as Map);
  }
  Future<List<Map<String, dynamic>>> inventory() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.rawQuery('''SELECT i.id, i.tool_id, i.station, i.quantity, i.notes, i.tool_number, i.holder_ref, i.gauge_length_mm, i.stickout_mm, t.payload
      FROM tool_inventory i LEFT JOIN tools t ON t.id=i.tool_id ORDER BY i.station''');
    return rows.map((r) {
      final decoded = jsonDecode((r['payload'] as String?) ?? '{}') as Map<String, dynamic>;
      return {...decoded, 'inventory_id': r['id'], 'station': r['station'], 'quantity': r['quantity'], 'inventory_notes': r['notes'], 'tool_number': r['tool_number'], 'holder_ref': r['holder_ref'], 'gauge_length_mm': r['gauge_length_mm'], 'stickout_mm': r['stickout_mm']};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _rows(String table) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query(table, columns: ['payload'], orderBy: 'id');
    return rows.map((r) => jsonDecode(r['payload'] as String) as Map<String, dynamic>).toList();
  }

  Future<void> addCustomMachine({required String id, required String manufacturer, required String model, required String controller, required String technology, required String axes, String? sourceUrl, String? notes}) async {
    final db = await LocalDatabase.instance.database;
    final payload = {'id':id,'manufacturer':manufacturer,'model':model,'controller':controller,'technology':technology.split(',').map((e)=>e.trim()).where((e)=>e.isNotEmpty).toList(),'axes':axes.split(',').map((e)=>e.trim()).where((e)=>e.isNotEmpty).toList(),'support_status':'machine_specific','needs_exact_options':true,'source_url':sourceUrl,'notes':notes ?? 'User-defined discovery profile. Exact machine options, kinematics and postprocessor remain unverified.'};
    await db.insert('machine_catalog', {'id':id,'payload':jsonEncode(payload)}, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<void> addToInventory({required String toolId, required String station, int quantity = 1, String? notes, String? toolNumber, String? holderRef, double? gaugeLengthMm, double? stickoutMm}) async {
    final db = await LocalDatabase.instance.database;
    await db.insert('tool_inventory', {'id':'${toolId}_${DateTime.now().microsecondsSinceEpoch}', 'tool_id':toolId, 'station':station, 'tool_number':toolNumber, 'holder_ref':holderRef, 'gauge_length_mm':gaugeLengthMm, 'stickout_mm':stickoutMm, 'quantity':quantity, 'notes':notes}, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<void> addCustomMaterial({required String id, required String name, required String group, required String standard, String? sourceUrl, String? notes}) async {
    final db = await LocalDatabase.instance.database;
    final payload = {'id':id,'name':name,'group':group,'standards':standard,'forms':['custom'],'notes':notes ?? 'User-defined material; verify supplier datasheet.','source_url':sourceUrl,'source_type':'user_supplied','cutting_data_status':'not_provided','requires_grade_confirmation':true};
    await db.insert('materials', {'id':id,'payload':jsonEncode(payload)}, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<void> addCustomTool({required String id, required String name, required String category, required String process, required String manufacturer, String? sku, String? sourceUrl, String? notes}) async {
    final db = await LocalDatabase.instance.database;
    final payload = {'id':id,'name':name,'category':category,'process':process,'manufacturer':manufacturer,'sku':sku,'source_url':sourceUrl,'family':'custom','geometry':{},'cutting_data_status':'not_provided','verified_for_machine':false,'notes':notes ?? 'User-defined tool; verify exact manufacturer datasheet.'};
    await db.insert('tools', {'id':id,'payload':jsonEncode(payload)}, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<void> removeFromInventory(String id) async {
    final db = await LocalDatabase.instance.database;
    await db.delete('tool_inventory', where: 'id=?', whereArgs: [id]);
  }
}
