/// Dedicated Haas DS-30Y and Victor Vturn A26Y preview contracts.
///
/// This service intentionally emits only configured X/Z G00/G01 moves.
/// It is not an OEM-qualified postprocessor and never releases production NC.
class Nc33AxisProfile {
  const Nc33AxisProfile({required this.enabled, this.min, this.max});
  final bool enabled;
  final double? min;
  final double? max;

  factory Nc33AxisProfile.fromJson(Map<String, dynamic> json) => Nc33AxisProfile(
        enabled: json['enabled'] == true,
        min: (json['min'] as num?)?.toDouble(),
        max: (json['max'] as num?)?.toDouble(),
      );
}

class Nc33DialectProfile {
  const Nc33DialectProfile({
    required this.machineId,
    required this.machine,
    required this.controller,
    required this.axes,
    required this.codeMap,
    required this.startupBlocks,
    required this.workOffsets,
    required this.maxRpm,
    required this.maxFeed,
    this.productionRelease = false,
  });

  final String machineId;
  final String machine;
  final String controller;
  final Map<String, Nc33AxisProfile> axes;
  final Map<String, String> codeMap;
  final List<String> startupBlocks;
  final List<String> workOffsets;
  final double maxRpm;
  final double maxFeed;
  final bool productionRelease;

  factory Nc33DialectProfile.fromJson(Map<String, dynamic> json) {
    final rawAxes = Map<String, dynamic>.from(json['axes'] as Map);
    final rawCodes = Map<String, dynamic>.from(json['code_map'] as Map);
    return Nc33DialectProfile(
      machineId: json['machine_id'] as String,
      machine: json['machine'] as String,
      controller: json['controller'] as String,
      axes: rawAxes.map((key, value) => MapEntry(
            key,
            Nc33AxisProfile.fromJson(Map<String, dynamic>.from(value as Map)),
          )),
      codeMap: rawCodes.map((key, value) => MapEntry(key, value as String)),
      startupBlocks: List<String>.from(json['startup_blocks'] as List),
      workOffsets: List<String>.from(json['work_offsets'] as List),
      maxRpm: (json['max_rpm'] as num).toDouble(),
      maxFeed: (json['max_feed'] as num).toDouble(),
      productionRelease: (json['qualification'] as Map)['production_release'] == true,
    );
  }
}

class Nc33Move {
  const Nc33Move({required this.rapid, required this.axes, this.feed});
  final bool rapid;
  final Map<String, double> axes;
  final double? feed;
}

class Nc33PreviewResult {
  const Nc33PreviewResult({
    required this.program,
    required this.machine,
    required this.controller,
    required this.productionExportAllowed,
    required this.warnings,
  });
  final String program;
  final String machine;
  final String controller;
  final bool productionExportAllowed;
  final List<String> warnings;
  String get status => 'simulation_preview_only';
}

class DedicatedTurningPostV33 {
  DedicatedTurningPostV33(this.profile, {required this.expectedMachineId}) {
    if (profile.machineId != expectedMachineId) {
      throw ArgumentError('Profilul aparține altui utilaj.');
    }
    if (profile.productionRelease) {
      throw ArgumentError('Postprocesorul v3.3 nu poate fi marcat production-released.');
    }
    const requiredCodes = [
      'rapid', 'linear', 'spindle_cw', 'spindle_stop',
      'coolant_on', 'coolant_off', 'program_end'
    ];
    for (final code in requiredCodes) {
      if (!profile.codeMap.containsKey(code)) {
        throw ArgumentError('Lipsește maparea $code.');
      }
    }
  }

  final Nc33DialectProfile profile;
  final String expectedMachineId;

  static String _fmt(double value) {
    if (!value.isFinite) throw ArgumentError('Valoare numerică nevalidă.');
    final result = value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
    return result.isEmpty || result == '-0' ? '0' : result;
  }

  String _axisWords(Map<String, double> axes) {
    if (axes.isEmpty) throw ArgumentError('Mișcarea nu conține axe.');
    final words = <String>[];
    for (final entry in axes.entries) {
      final axis = entry.key.toUpperCase();
      if (axis == 'C') {
        throw ArgumentError('Axa C necesită operație de indexare și mapare OEM dedicată.');
      }
      if (!const {'X', 'Y', 'Z'}.contains(axis)) {
        throw ArgumentError('Axa $axis nu este declarată de postprocesorul v3.3.');
      }
      final spec = profile.axes[axis];
      if (spec == null || !spec.enabled || spec.min == null || spec.max == null) {
        throw ArgumentError('Axa $axis este dezactivată/necalificată.');
      }
      final value = entry.value;
      if (!value.isFinite || value < spec.min! || value > spec.max!) {
        throw ArgumentError('Axa $axis depășește limitele profilului.');
      }
      words.add('$axis${_fmt(value)}');
    }
    return words.join(' ');
  }

  Nc33PreviewResult generatePreview({
    required String programNumber,
    required List<Nc33Move> moves,
    int tool = 1,
    int? toolOffset,
    double spindleRpm = 500,
    String workOffset = 'G54',
    bool coolant = true,
  }) {
    if (!RegExp(r'^\d{1,5}$').hasMatch(programNumber)) {
      throw ArgumentError('Numărul programului trebuie să conțină 1-5 cifre.');
    }
    if (moves.isEmpty) throw ArgumentError('Programul nu conține mișcări.');
    if (tool < 1 || tool > 99 || (toolOffset ?? tool) < 1 || (toolOffset ?? tool) > 99) {
      throw ArgumentError('Număr sculă/corecție invalid.');
    }
    if (!spindleRpm.isFinite || spindleRpm <= 0 || spindleRpm > profile.maxRpm) {
      throw ArgumentError('Turație invalidă sau peste limita profilului.');
    }
    if (!profile.workOffsets.contains(workOffset)) {
      throw ArgumentError('Origine de lucru nepermisă.');
    }
    final lines = <String>[
      '%',
      'O$programNumber (DARTAI V3.3 PREVIEW - ${profile.machine})',
      ...profile.startupBlocks,
      workOffset,
      'T${tool.toString().padLeft(2, '0')}${(toolOffset ?? tool).toString().padLeft(2, '0')}',
      'S${spindleRpm.round()} ${profile.codeMap['spindle_cw']}',
      if (coolant) profile.codeMap['coolant_on']!,
    ];
    for (var i = 0; i < moves.length; i++) {
      final move = moves[i];
      final words = _axisWords(move.axes);
      if (move.rapid) {
        lines.add('${profile.codeMap['rapid']} $words');
      } else {
        final feed = move.feed;
        if (feed == null || !feed.isFinite || feed <= 0 || feed > profile.maxFeed) {
          throw ArgumentError('Avans invalid la mișcarea ${i + 1}.');
        }
        lines.add('${profile.codeMap['linear']} $words F${_fmt(feed)}');
      }
    }
    if (coolant) lines.add(profile.codeMap['coolant_off']!);
    lines.addAll([profile.codeMap['spindle_stop']!, profile.codeMap['program_end']!, '%']);
    return Nc33PreviewResult(
      program: '${lines.join('\n')}\n',
      machine: profile.machine,
      controller: profile.controller,
      productionExportAllowed: false,
      warnings: const [
        'PREVIEW ONLY: profilul v3.3 nu este calificat OEM.',
        'Y este blocată până la confirmarea curselor și semnelor. C, sculele antrenate și codurile M specifice rămân blocate până la mapare OEM.',
        'Nu executa programul pe CNC; este necesară simulare independentă și dry-run controlat.',
      ],
    );
  }
}

class HaasDs30yPostV33 extends DedicatedTurningPostV33 {
  HaasDs30yPostV33(Nc33DialectProfile profile) : super(profile, expectedMachineId: 'haas_ds30y');
}

class VictorVturnA26yPostV33 extends DedicatedTurningPostV33 {
  VictorVturnA26yPostV33(Nc33DialectProfile profile) : super(profile, expectedMachineId: 'victor_vturn_a26y');
}
