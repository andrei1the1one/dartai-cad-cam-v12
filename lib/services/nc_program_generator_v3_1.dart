/// Profile-driven G/M-code preview generator. Not a universal postprocessor.
/// Production release remains blocked until the exact machine/post is qualified.
class NcAxisLimit {
  const NcAxisLimit({required this.enabled, required this.min, required this.max, this.rotary = false});
  final bool enabled, rotary;
  final double min, max;
}

class NcMachineDialect {
  const NcMachineDialect({required this.machine, required this.controller, required this.axes, required this.maxRpm, required this.maxFeed, this.productionReleased = false, this.workOffsets = const ['G54','G55','G56','G57','G58','G59']});
  final String machine, controller;
  final Map<String, NcAxisLimit> axes;
  final double maxRpm, maxFeed;
  final bool productionReleased;
  final List<String> workOffsets;
  static const demo = NcMachineDialect(
    machine: 'Profil multi-axă demonstrativ',
    controller: 'ISO/FANUC-style demo mapping — necalificat OEM',
    maxRpm: 6000, maxFeed: 5000,
    axes: {
      'X': NcAxisLimit(enabled:true,min:-500,max:500),
      'Y': NcAxisLimit(enabled:true,min:-300,max:300),
      'Z': NcAxisLimit(enabled:true,min:-800,max:800),
      'A': NcAxisLimit(enabled:true,min:-360,max:360,rotary:true),
      'B': NcAxisLimit(enabled:true,min:-120,max:120,rotary:true),
      'C': NcAxisLimit(enabled:true,min:-360,max:360,rotary:true),
      'U': NcAxisLimit(enabled:false,min:-500,max:500),
      'V': NcAxisLimit(enabled:false,min:-500,max:500),
      'W': NcAxisLimit(enabled:false,min:-800,max:800),
    },
  );
}

class NcMoveV31 {
  const NcMoveV31({required this.rapid, required this.axes, this.feed});
  final bool rapid;
  final Map<String,double> axes;
  final double? feed;
}

class NcGenerationResultV31 {
  const NcGenerationResultV31({required this.code, required this.productionAllowed, required this.warnings});
  final String code;
  final bool productionAllowed;
  final List<String> warnings;
}

class NcProgramGeneratorV31 {
  const NcProgramGeneratorV31(this.dialect);
  final NcMachineDialect dialect;
  static String _fmt(double v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

  NcGenerationResultV31 generate({required String programNumber, required List<NcMoveV31> moves, int tool = 1, double spindleRpm = 500, double feed = 120, String workOffset = 'G54', bool coolant = true}) {
    if (!RegExp(r'^\d{1,5}$').hasMatch(programNumber)) throw ArgumentError('Număr program invalid.');
    if (moves.isEmpty) throw ArgumentError('Nu există mișcări.');
    if (tool < 1 || tool > 999) throw ArgumentError('Număr sculă invalid.');
    if (spindleRpm <= 0 || spindleRpm > dialect.maxRpm) throw ArgumentError('Turație în afara profilului.');
    if (feed <= 0 || feed > dialect.maxFeed) throw ArgumentError('Avans în afara profilului.');
    if (!dialect.workOffsets.contains(workOffset)) throw ArgumentError('Origine de lucru nepermisă.');
    final lines = <String>['%', 'O$programNumber (DARTAI V3.1 MULTI-AXIS PREVIEW)', 'G21 G90 G17 G94 G40 G80', workOffset, 'T${tool.toString().padLeft(2,'0')}', 'S${spindleRpm.round()} M03', if (coolant) 'M08'];
    for (var i=0; i<moves.length; i++) {
      final move=moves[i];
      if (move.axes.isEmpty) throw ArgumentError('Mișcarea ${i+1} nu are coordonate.');
      final words=<String>[];
      for (final entry in move.axes.entries) {
        final axis=entry.key.toUpperCase();
        final limit=dialect.axes[axis];
        if (limit == null || !limit.enabled) throw ArgumentError('Axa $axis nu este activată în profil.');
        if (!entry.value.isFinite || entry.value < limit.min || entry.value > limit.max) throw ArgumentError('Limita axei $axis depășită.');
        words.add('$axis${_fmt(entry.value)}');
      }
      if (move.rapid) { lines.add('G00 ${words.join(' ')}'); }
      else {
        final f=move.feed ?? feed;
        if (f <= 0 || f > dialect.maxFeed) throw ArgumentError('Avans invalid la mișcarea ${i+1}.');
        lines.add('G01 ${words.join(' ')} F${_fmt(f)}');
      }
    }
    if (coolant) lines.add('M09');
    lines.addAll(['M05','M30','%']);
    final released=dialect.productionReleased;
    return NcGenerationResultV31(code:'${lines.join('\n')}\n', productionAllowed:released, warnings: released ? const [] : const ['PREVIEW SIMULARE: profilul demonstrativ nu este calificat pentru producție.','Nu executa acest program pe utilaj. Confirmă codurile G/M, cinematica, limitele, originea, sculele, prinderea și postprocesorul OEM.']);
  }
}
