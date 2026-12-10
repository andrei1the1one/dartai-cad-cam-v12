import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'app/cnc_ai_studio_app.dart';
import 'i18n/app_locale.dart';
import 'services/catalog_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await AppLocaleController.instance.load();
  try { await CatalogRepository.instance.initialize(); } catch (_) { /* Catalog screen reports recoverable load errors. */ }
  runApp(const CncAiStudioApp());
}
