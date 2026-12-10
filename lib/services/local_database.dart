import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Local-first SQLite database. Catalog seed data is loaded from versioned
/// JSON assets and can be extended with user inventory/profile records.
class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    _db = await openDatabase(
      p.join(dir.path, 'dartai_cad_cam.sqlite'),
      version: 3,
      onCreate: (db, version) async => _createSchema(db),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createCatalogSchema(db);
        if (oldVersion < 3) await _createGlobalCatalogSchema(db);
      },
    );
    return _db!;
  }

  Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('CREATE TABLE projects (id TEXT PRIMARY KEY, name TEXT NOT NULL, payload TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL, sync_state TEXT NOT NULL DEFAULT \'local\')');
    await db.execute('CREATE TABLE machine_profiles (id TEXT PRIMARY KEY, payload TEXT NOT NULL, updated_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE audit_events (id INTEGER PRIMARY KEY AUTOINCREMENT, project_id TEXT, event_type TEXT NOT NULL, payload TEXT NOT NULL, created_at TEXT NOT NULL)');
    await _createCatalogSchema(db);
    await _createGlobalCatalogSchema(db);
  }

  Future<void> _createGlobalCatalogSchema(DatabaseExecutor db) async {
    await db.execute('CREATE TABLE IF NOT EXISTS global_machine_catalog (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_global_machine_catalog_name ON global_machine_catalog(id)');
  }

  Future<void> _createCatalogSchema(DatabaseExecutor db) async {
    await db.execute('CREATE TABLE IF NOT EXISTS materials (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
    await db.execute('CREATE TABLE IF NOT EXISTS tools (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
    await db.execute('CREATE TABLE IF NOT EXISTS machine_catalog (id TEXT PRIMARY KEY, payload TEXT NOT NULL)');
    await db.execute('''CREATE TABLE IF NOT EXISTS tool_inventory (
      id TEXT PRIMARY KEY, tool_id TEXT NOT NULL, station TEXT NOT NULL,
      tool_number TEXT, holder_ref TEXT, gauge_length_mm REAL, stickout_mm REAL,
      quantity INTEGER NOT NULL DEFAULT 1, notes TEXT,
      FOREIGN KEY(tool_id) REFERENCES tools(id) ON DELETE RESTRICT)''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_tool_inventory_tool ON tool_inventory(tool_id)');
    await db.execute('CREATE TABLE IF NOT EXISTS app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
  }
}
