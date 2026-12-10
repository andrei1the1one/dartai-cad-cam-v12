import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Etapele de maturitate sunt intenționat distincte: integrarea codului nu
/// certifică automat compatibilitatea cu utilajul fizic.
enum PostQualificationLevel {
  catalogOnly,
  adapterRequired,
  integratedTested,
  sourceDerivedUnverified,
  machineVerified,
}

class MachinePostBinding {
  const MachinePostBinding({
    required this.machineId,
    required this.controllerId,
    required this.controllerVersion,
    required this.technology,
    required this.axes,
    required this.options,
  });

  final String machineId;
  final String controllerId;
  final String controllerVersion;
  final String technology;
  final Set<String> axes;
  final Set<String> options;

  /// Amprentă stabilă pentru combinația exactă mașină/control/opțiuni.
  String get fingerprint {
    final canonical = <String, Object>{
      'machine_id': machineId,
      'controller_id': controllerId,
      'controller_version': controllerVersion,
      'technology': technology,
      'axes': axes.toList()..sort(),
      'options': options.toList()..sort(),
    };
    return sha256.convert(utf8.encode(jsonEncode(canonical))).toString();
  }
}

class PostQualificationEvidence {
  const PostQualificationEvidence({
    required this.sourceUrl,
    required this.licenseId,
    required this.postVersion,
    required this.fixtureSetId,
    required this.fixtureTestsPassed,
    required this.exactMachineFingerprint,
    required this.machineSampleReviewed,
    required this.simulationReviewed,
    required this.technologistApproval,
  });

  final String sourceUrl;
  final String licenseId;
  final String postVersion;
  final String fixtureSetId;
  final bool fixtureTestsPassed;
  final String? exactMachineFingerprint;
  final bool machineSampleReviewed;
  final bool simulationReviewed;
  final bool technologistApproval;
}

class PostQualificationResult {
  const PostQualificationResult({
    required this.canGeneratePreview,
    required this.canReleaseNc,
    required this.blockers,
    required this.machineFingerprint,
  });

  final bool canGeneratePreview;
  final bool canReleaseNc;
  final List<String> blockers;
  final String machineFingerprint;
}

/// Fail-closed gate pentru legarea unui post de configurația concretă.
/// Preview-ul poate fi permis după teste software; eliberarea NC cere dovezi
/// pe mașina exactă și aprobare tehnologică.
class PostprocessorQualification {
  static PostQualificationResult evaluate({
    required PostQualificationLevel level,
    required MachinePostBinding machine,
    required PostQualificationEvidence evidence,
  }) {
    final blockers = <String>[];
    if (evidence.sourceUrl.trim().isEmpty) blockers.add('Lipsește sursa postprocesorului.');
    if (evidence.licenseId.trim().isEmpty) blockers.add('Licența postprocesorului nu este identificată.');
    if (evidence.postVersion.trim().isEmpty) blockers.add('Lipsește versiunea postprocesorului.');
    if (evidence.fixtureSetId.trim().isEmpty || !evidence.fixtureTestsPassed) {
      blockers.add('Setul de teste golden nu este complet sau nu a trecut.');
    }
    if (level == PostQualificationLevel.catalogOnly ||
        level == PostQualificationLevel.adapterRequired) {
      blockers.add('Nu există încă un adaptor executabil integrat.');
    }
    final preview = blockers.isEmpty &&
        (level == PostQualificationLevel.integratedTested ||
         level == PostQualificationLevel.sourceDerivedUnverified ||
         level == PostQualificationLevel.machineVerified);
    final releaseBlockers = List<String>.from(blockers);
    if (evidence.exactMachineFingerprint != machine.fingerprint) {
      releaseBlockers.add('Dovezile nu corespund amprentei exacte a mașinii/controlerului/opțiunilor.');
    }
    if (!evidence.machineSampleReviewed) releaseBlockers.add('Lipsește revizia unui program NC de referință pentru mașina exactă.');
    if (!evidence.simulationReviewed) releaseBlockers.add('Lipsește simularea verificată pentru configurația exactă.');
    if (!evidence.technologistApproval) releaseBlockers.add('Lipsește aprobarea tehnologului/operatorului responsabil.');
    if (level != PostQualificationLevel.machineVerified) {
      releaseBlockers.add('Postprocesorul nu are statut machineVerified.');
    }

    final release = preview && releaseBlockers.isEmpty;
    return PostQualificationResult(
      canGeneratePreview: preview,
      canReleaseNc: release,
      blockers: List.unmodifiable(releaseBlockers),
      machineFingerprint: machine.fingerprint,
    );
  }
}
