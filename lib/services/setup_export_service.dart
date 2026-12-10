import 'dart:convert';
import 'package:file_picker/file_picker.dart';

class SetupExportService {
  static Future<String?> exportSetup({required Map<String, dynamic> payload}) async {
    final bytes = utf8.encode(const JsonEncoder.withIndent('  ').convert({
      'format': 'DartAi Manufacturing Setup Sheet',
      'schema_version': 1,
      'created_at_utc': DateTime.now().toUtc().toIso8601String(),
      'warning': 'This file is a setup sheet, NOT executable NC/G-code.',
      ...payload,
    }));
    return FilePicker.platform.saveFile(
      dialogTitle: 'Export DartAi setup sheet',
      fileName: 'dartai_manufacturing_setup.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: bytes,
    );
  }
}
