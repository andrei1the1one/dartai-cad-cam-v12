import 'post_processor.dart';

/// Postprocesor pentru Victor Vturn A26Y (Fanuc 0i-TF).
///
/// Formatul este dedus din programul exemplu O20300 (strunjire, filet G76,
/// retragere cu G28 U0 / G53 Z-300). Ce NU este acoperit încă: axa C, sculele
/// rotative (M45/M68/M204), pinola, găurirea G83 și sub-axul. Codurile M
/// specifice mașinii rămân de validat cu manualul.
class VictorFanucPostProcessor extends CncPostProcessor {
  VictorFanucPostProcessor({this.safeZMachine = -300});

  /// Poziția Z mașină pentru retragere (G53), ca în O20300.
  final double safeZMachine;

  @override
  String get machineName => 'Victor Vturn A26Y';

  /// Numere în stil Fanuc: `50.`, `-0.8`, `0.201` (fără zerouri inutile,
  /// maxim 3 zecimale, punct zecimal mereu prezent).
  static String fmt(double v) {
    var s = v.toStringAsFixed(3);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s == '-0.' || s == '0.') return '0.';
    return s;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  String programStart({required String programNumber, String? comment}) {
    final c = (comment == null || comment.isEmpty) ? '' : '($comment)';
    return '%\nO$programNumber$c\n';
  }

  @override
  String toolChange({
    required int tool,
    required int offset,
    String? comment,
    String workOffset = 'G54',
  }) {
    final c = (comment == null || comment.isEmpty) ? '' : '($comment)';
    return 'T${_two(tool)}${_two(offset)}$c\n$workOffset\n';
  }

  @override
  String constantSurfaceSpeed({
    required double surfaceSpeedMPerMin,
    required double maxRpm,
    bool reverse = false,
  }) {
    final m = reverse ? 'M4' : 'M3';
    return 'G50S${maxRpm.round()}\nG96S${surfaceSpeedMPerMin.round()}$m\n';
  }

  @override
  String constantRpm({required double rpm, bool reverse = false}) {
    final m = reverse ? 'M04' : 'M03';
    return 'G97S${rpm.round()}$m\n';
  }

  String _axes({double? x, double? z}) {
    final b = StringBuffer();
    if (x != null) b.write('X${fmt(x)}');
    if (z != null) b.write('Z${fmt(z)}');
    return b.toString();
  }

  @override
  String rapid({double? x, double? z}) {
    final a = _axes(x: x, z: z);
    if (a.isEmpty) return '';
    return 'G00$a\n';
  }

  @override
  String linear({double? x, double? z, required double feed}) {
    final a = _axes(x: x, z: z);
    if (a.isEmpty) return '';
    return 'G01${a}F${fmt(feed)}\n';
  }

  @override
  String threadCycle({
    required double endX,
    required double endZ,
    required double pitch,
    required double threadDepth,
    required double firstCut,
  }) {
    // Primul bloc: P040060 = 4 treceri de finisare, 6 mm ieșire, ca în O20300;
    // Q = adâncime minimă, R = finisare. Valorile se confirmă pe mașină.
    final depth = (threadDepth * 1000).round();
    final first = (firstCut * 1000).round();
    return 'G76P040060Q200R100\n'
        'G76X${fmt(endX)}Z${fmt(endZ)}P${depth}Q${first}F${fmt(pitch)}\n';
  }

  @override
  String coolant({required bool on}) => on ? 'M08\n' : 'M09\n';

  @override
  String retractToSafe() => 'G0G28U0\nG0G53Z${fmt(safeZMachine)}\n';

  @override
  String spindleStop() => 'M5\n';

  @override
  String optionalStop() => 'M01\n';

  @override
  String programEnd() => 'M30\n%\n';
}
