import 'post_processor.dart';

/// Postprocesor pentru Haas DS-30Y.
///
/// Formatul este dedus din programul O25465 (Bauer, D95-P2-P3): antet cu
/// comentarii, `T0202 (...)` urmat de linia de siguranță
/// `G00 G18 G40 G80 G99`, `G50`/`G96`, retragere cu `G53 X0.` + `G54 Z300.`,
/// filet G76 într-un singur bloc (K, D, A, P, F).
///
/// Ce NU este acoperit încă: scule rotative și axa C/Y (M133, M88, G243),
/// transferul pe sub-ax (G199, M110/M111), gravura, compensarea razei
/// (G41/G42). M24 este folosit pentru a dezactiva șanfrenul la ieșirea
/// filetului; verifică setările 95/96 și intenția programului.
class HaasDs30yPostProcessor extends CncPostProcessor {
  HaasDs30yPostProcessor({
    this.safeXMachine = 0,
    this.safeZWork = 300,
    this.threadPreCode = 'M24',
  });

  /// Poziția X mașină pentru retragere (G53), ca în O25465.
  final double safeXMachine;

  /// Poziția Z în coordonate de piesă pentru retragere.
  final double safeZWork;

  /// Cod M emis înaintea ciclului de filet. M24 = fără șanfren la ieșirea
  /// filetului; gol = păstrează comportamentul implicit al controlului.
  /// M24 este documentat de Haas; verifică setările 95/96.
  final String threadPreCode;

  String _activeOffset = 'G54';

  @override
  String get machineName => 'Haas DS-30Y';

  static String fmt(double v) {
    var s = v.toStringAsFixed(3);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = '${s}0';
    if (s == '-0.0') return '0.0';
    return s;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  String programStart({required String programNumber, String? comment}) {
    final c = (comment == null || comment.isEmpty) ? '' : ' ($comment)';
    return '%\nO$programNumber$c\n';
  }

  @override
  String toolChange({
    required int tool,
    required int offset,
    String? comment,
    String workOffset = 'G54',
  }) {
    _activeOffset = workOffset;
    final c = (comment == null || comment.isEmpty) ? '' : ' ($comment)';
    return 'T${_two(tool)}${_two(offset)}$c\n'
        '$workOffset\n'
        'G00 G18 G40 G80 G99\n';
  }

  @override
  String constantSurfaceSpeed({
    required double surfaceSpeedMPerMin,
    required double maxRpm,
    bool reverse = false,
  }) {
    final m = reverse ? 'M4' : 'M3';
    return 'G50 S${maxRpm.round()}\nG96 S${surfaceSpeedMPerMin.round()} $m\n';
  }

  @override
  String constantRpm({required double rpm, bool reverse = false}) {
    final m = reverse ? 'M04' : 'M03';
    return 'G97 S${rpm.round()} $m\n';
  }

  String _axes({double? x, double? z}) {
    final parts = <String>[];
    if (x != null) parts.add('X${fmt(x)}');
    if (z != null) parts.add('Z${fmt(z)}');
    return parts.join(' ');
  }

  @override
  String rapid({double? x, double? z}) {
    final a = _axes(x: x, z: z);
    if (a.isEmpty) return '';
    return 'G00 $a\n';
  }

  @override
  String linear({double? x, double? z, required double feed}) {
    final a = _axes(x: x, z: z);
    if (a.isEmpty) return '';
    return 'G01 $a F${fmt(feed)}\n';
  }

  @override
  String threadCycle({
    required double endX,
    required double endZ,
    required double pitch,
    required double threadDepth,
    required double firstCut,
  }) {
    // Haas G76 într-un bloc: K = înălțimea filetului, D = prima trecere,
    // A = unghiul sculei (60), P1 = adâncime constantă pe un singur flanc.
    final pre = threadPreCode.isEmpty ? '' : '$threadPreCode\n';
    return '${pre}G76 X${fmt(endX)} Z${fmt(endZ)} K${fmt(threadDepth)} '
        'D${fmt(firstCut)} A60 P1 F${fmt(pitch)}\n';
  }

  @override
  String coolant({required bool on}) => on ? 'M08\n' : 'M09\n';

  @override
  String spindleStop() => 'M05\n';

  @override
  String retractToSafe() =>
      'G00 G53 X${fmt(safeXMachine)}\nG00 $_activeOffset Z${fmt(safeZWork)}\n';

  @override
  String optionalStop() => 'M01\n';

  @override
  String programEnd() => 'M30\n%\n';
}
