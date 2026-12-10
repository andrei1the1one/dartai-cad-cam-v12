import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;

class FrozenSpec {
  const FrozenSpec({
    required this.partName,
    required this.material,
    required this.machineId,
    required this.controller,
    required this.operations,
    required this.axes,
    required this.dimensions,
    required this.sha256,
    required this.frozenAtIso,
  });

  final String partName;
  final String material;
  final String machineId;
  final String controller;
  final List<String> operations;
  final List<String> axes;
  final Map<String, double> dimensions;
  final String sha256;
  final String frozenAtIso;

  factory FrozenSpec.freeze({
    required String partName,
    required String material,
    required String machineId,
    required String controller,
    required List<String> operations,
    required Set<String> axes,
    required Map<String, double> dimensions,
    DateTime? timestamp,
  }) {
    if (partName.trim().isEmpty || machineId.trim().isEmpty || controller.trim().isEmpty) {
      throw ArgumentError('Numele piesei, ID-ul mașinii și controlerul sunt obligatorii.');
    }
    for (final entry in dimensions.entries) {
      if (entry.key.trim().isEmpty || !entry.value.isFinite) {
        throw ArgumentError('Dimensiunile FrozenSpec trebuie să aibă chei și valori finite.');
      }
    }
    final sortedOps = [...operations]..sort();
    final sortedAxes = [...axes]..sort();
    final sortedDims = Map<String, double>.fromEntries(
      dimensions.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    final ts = (timestamp ?? DateTime.now().toUtc()).toIso8601String();

    final canonicalPayload = _canonicalPayload(
      partName: partName.trim(),
      material: material.trim(),
      machineId: machineId.trim(),
      controller: controller.trim(),
      operations: sortedOps,
      axes: sortedAxes,
      dimensions: sortedDims,
    );

    final digest = crypto.sha256.convert(utf8.encode(canonicalPayload)).toString();

    return FrozenSpec(
      partName: partName.trim(),
      material: material.trim(),
      machineId: machineId.trim(),
      controller: controller.trim(),
      operations: sortedOps,
      axes: sortedAxes,
      dimensions: sortedDims,
      sha256: digest,
      frozenAtIso: ts,
    );
  }

  /// Verifies the immutable manufacturing inputs; timestamp is metadata,
  /// not part of the content digest.
  bool verifyIntegrity() {
    final canonicalPayload = _canonicalPayload(
      partName: partName,
      material: material,
      machineId: machineId,
      controller: controller,
      operations: operations,
      axes: axes,
      dimensions: dimensions,
    );
    return crypto.sha256.convert(utf8.encode(canonicalPayload)).toString() == sha256;
  }

  static String _canonicalPayload({
    required String partName,
    required String material,
    required String machineId,
    required String controller,
    required List<String> operations,
    required List<String> axes,
    required Map<String, double> dimensions,
  }) => jsonEncode({
        'partName': partName.trim(),
        'material': material.trim(),
        'machineId': machineId.trim(),
        'controller': controller.trim(),
        'operations': [...operations]..sort(),
        'axes': [...axes]..sort(),
        'dimensions': Map<String, double>.fromEntries(
          dimensions.entries.toList()
            ..sort((a, b) => a.key.compareTo(b.key)),
        ),
      });

  Map<String, dynamic> toJson() => {
        'partName': partName,
        'material': material,
        'machineId': machineId,
        'controller': controller,
        'operations': operations,
        'axes': axes,
        'dimensions': dimensions,
        'sha256': sha256,
        'frozenAtIso': frozenAtIso,
      };
}
