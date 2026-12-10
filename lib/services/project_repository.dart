import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/cnc_project.dart';

class ProjectRepository {
  static const _fileName = 'cnc_ai_studio_projects.json';

  Future<File> _projectFile() async {
    final directory = await getApplicationDocumentsDirectory();
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return File('${directory.path}/$_fileName');
  }

  Future<List<CncProject>> loadProjects() async {
    final file = await _projectFile();
    if (!await file.exists()) return [];

    try {
      final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
      return decoded
          .map((item) => CncProject.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } on FormatException {
      throw const FormatException(
        'Fișierul local de proiecte nu conține JSON valid.',
      );
    } on TypeError {
      throw const FormatException(
        'Structura fișierului local de proiecte este invalidă.',
      );
    }
  }

  Future<void> saveProjects(List<CncProject> projects) async {
    final file = await _projectFile();
    final payload = projects.map((project) => project.toJson()).toList();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
      flush: true,
    );
  }

  Future<String> getStoragePath() async => (await _projectFile()).path;
}
