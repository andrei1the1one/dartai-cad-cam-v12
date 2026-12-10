import 'dart:convert';
import 'package:flutter/services.dart';

/// Offline controller-family registry. A registry match is discovery metadata,
/// never proof that a machine-specific postprocessor is safe or executable.
class ControllerRegistryService {
  ControllerRegistryService._();
  static final ControllerRegistryService instance = ControllerRegistryService._();
  List<Map<String, dynamic>>? _cache;
  Map<String, dynamic>? _counts;

  Future<List<Map<String, dynamic>>> all() async {
    if (_cache != null) return _cache!;
    final raw = jsonDecode(await rootBundle.loadString(
      'assets/catalogs/controller_catalog_stage22.json',
    )) as Map<String, dynamic>;
    _counts = Map<String, dynamic>.from(raw['counts'] as Map);
    _cache = (raw['controllers'] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
    return _cache!;
  }

  Future<Map<String, dynamic>> counts() async {
    await all();
    return Map<String, dynamic>.from(_counts ?? const {});
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    final rows = await all();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return rows;
    return rows.where((row) {
      final haystack = [
        row['manufacturer'], row['controller_family'], row['controller_model'],
        row['generation'], row['technology_scope'], row['verification_status'],
        ...(row['programming_modes'] as List? ?? const []),
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList(growable: false);
  }

  Future<Map<String, dynamic>?> byId(String id) async {
    final rows = await all();
    for (final row in rows) {
      if (row['id'] == id) return row;
    }
    return null;
  }

  /// Always false in the discovery catalogue. NC authorization must come from
  /// a separate machine-specific validation and approval workflow.
  bool canAuthorizeNc(String controllerId) => false;
}
