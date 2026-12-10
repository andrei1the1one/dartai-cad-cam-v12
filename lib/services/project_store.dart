import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'local_database.dart';

class ProjectStore {
  Future<void> put({required String id, required String name, required Map<String, Object?> payload}) async {
    final db = await LocalDatabase.instance.database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.insert('projects', {
      'id': id, 'name': name, 'payload': jsonEncode(payload),
      'created_at': now, 'updated_at': now, 'sync_state': 'local',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, Object?>>> all() async {
    final db = await LocalDatabase.instance.database;
    return db.query('projects', orderBy: 'updated_at DESC');
  }
}
