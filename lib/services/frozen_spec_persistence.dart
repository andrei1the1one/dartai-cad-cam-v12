import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'frozen_spec.dart';

class FrozenSpecPersistence {
  static const String tableName = 'frozen_specs';
  static Database? _db;

  static Future<Database> openAppDb() async {
    if (_db != null && _db!.isOpen) return _db!;


    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'dartai_cam.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async => ensureTable(db),
    );
    await ensureTable(_db!);
    return _db!;
  }

  static Future<void> ensureTable(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS $tableName (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_id TEXT NOT NULL,
  sha256 TEXT NOT NULL,
  part_name TEXT NOT NULL,
  material TEXT NOT NULL,
  machine_id TEXT NOT NULL,
  controller TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  nc_code TEXT NOT NULL,
  frozen_at_iso TEXT NOT NULL,
  UNIQUE(project_id, sha256)
)
''');
  }

  static Future<void> saveSnapshot({
    required Database db,
    required String projectId,
    required FrozenSpec spec,
    required String ncCode,
  }) async {
    if (!spec.verifyIntegrity()) {
      throw ArgumentError('FrozenSpec nu trece verificarea SHA-256.');
    }
    await ensureTable(db);
    await db.insert(
      tableName,
      {
        'project_id': projectId,
        'sha256': spec.sha256,
        'part_name': spec.partName,
        'material': spec.material,
        'machine_id': spec.machineId,
        'controller': spec.controller,
        'payload_json': jsonEncode(spec.toJson()),
        'nc_code': ncCode,
        'frozen_at_iso': spec.frozenAtIso,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, Object?>>> listByProject(
    Database db,
    String projectId,
  ) async {
    await ensureTable(db);
    return db.query(
      tableName,
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'id DESC',
    );
  }
}
