/// Validator static pentru un subset de G-code de strung Haas/Fanuc.
/// Nu înlocuiește simularea, verificarea pe manual sau rularea în Graphics.
enum GcodeIssueLevel { error, warning, info }

class GcodeIssue {
  const GcodeIssue({
    required this.line,
    required this.level,
    required this.code,
    required this.message,
  });

  final int line;
  final GcodeIssueLevel level;
  final String code;
  final String message;
}

class GcodeValidationResult {
  const GcodeValidationResult(this.issues);
  final List<GcodeIssue> issues;

  int get errors => issues.where((i) => i.level == GcodeIssueLevel.error).length;
  int get warnings =>
      issues.where((i) => i.level == GcodeIssueLevel.warning).length;
  bool get hasErrors => errors > 0;
}

class GcodeValidator {
  static final RegExp _word =
      RegExp(r'([A-Z])\s*([+-]?(?:\d+\.?\d*|\.\d+))', caseSensitive: false);

  /// Elimină comentariile în paranteze și comentariile de tip `;`.
  /// Detectează separat parantezele neechilibrate, inclusiv cele imbricate.
  String _stripComments(String raw, void Function() onUnbalanced) {
    final output = StringBuffer();
    var depth = 0;
    var unbalanced = false;
    for (final rune in raw.runes) {
      if (rune == 59 && depth == 0) break; // ; comment
      if (rune == 40) {
        depth++;
        continue;
      }
      if (rune == 41) {
        if (depth == 0) {
          unbalanced = true;
        } else {
          depth--;
        }
        continue;
      }
      if (depth == 0) output.writeCharCode(rune);
    }
    if (depth != 0 || unbalanced) onUnbalanced();
    return output.toString().trim();
  }

  GcodeValidationResult validate(String source) {
    final issues = <GcodeIssue>[];
    final lines = source.split(RegExp(r'\r?\n'));
    var hasG50Limit = false;
    var hasM30 = false;
    var seenProgramStart = false;
    int? modalMotion; // G00/G01/G02/G03

    void add(int line, GcodeIssueLevel level, String code, String message) {
      issues.add(GcodeIssue(
          line: line, level: level, code: code, message: message));
    }

    for (var index = 0; index < lines.length; index++) {
      final raw = lines[index];
      final lineNo = index + 1;
      final uncommented = _stripComments(raw, () => add(
          lineNo,
          GcodeIssueLevel.error,
          'PARENTHESIS',
          'Comentariu între paranteze neînchis sau paranteză fără pereche.'));
      if (uncommented.isEmpty || uncommented.startsWith('%')) continue;
      final upper = uncommented.toUpperCase();
      if (RegExp(r'^O\d+').hasMatch(upper)) seenProgramStart = true;
      if (RegExp(r'\bM0?30\b').hasMatch(upper)) hasM30 = true;

      final words = _word.allMatches(upper).toList();
      final byLetter = <String, List<double>>{};
      for (final match in words) {
        final letter = match.group(1)!.toUpperCase();
        final value = double.tryParse(match.group(2)!);
        if (value != null) byLetter.putIfAbsent(letter, () => []).add(value);
      }

      for (final axis in const ['X', 'Z', 'Y', 'C', 'A', 'B']) {
        if ((byLetter[axis]?.length ?? 0) > 1) {
          add(lineNo, GcodeIssueLevel.error, 'DUPLICATE_AXIS',
              'Axa $axis apare de mai multe ori în același bloc.');
        }
      }

      final gCodes = byLetter['G'] ?? const <double>[];
      final motionCodes = gCodes
          .where((g) => [0, 1, 2, 3].contains(g.round()) && g == g.round())
          .map((g) => g.toInt())
          .toSet();
      if (motionCodes.length > 1) {
        add(lineNo, GcodeIssueLevel.error, 'MOTION_CONFLICT',
            'Blocul conține mai multe moduri de mișcare G00/G01/G02/G03.');
      }
      if (motionCodes.length == 1) modalMotion = motionCodes.first;

      final mCodes = byLetter['M'] ?? const <double>[];
      if (mCodes.contains(3) && mCodes.contains(4)) {
        add(lineNo, GcodeIssueLevel.error, 'SPINDLE_DIRECTION',
            'M03 și M04 sunt comandate simultan.');
      }
      if ((byLetter['F']?.any((f) => f <= 0) ?? false)) {
        add(lineNo, GcodeIssueLevel.error, 'FEED_VALUE',
            'Avansul F trebuie să fie pozitiv.');
      }
      if ((byLetter['S']?.any((s) => s <= 0) ?? false)) {
        add(lineNo, GcodeIssueLevel.error, 'SPINDLE_SPEED',
            'Turația sau viteza S trebuie să fie pozitivă.');
      }

      if (gCodes.any((g) => g == 50) && (byLetter['S']?.isNotEmpty ?? false)) {
        hasG50Limit = true;
      }
      if (gCodes.any((g) => g == 96) && !hasG50Limit) {
        add(lineNo, GcodeIssueLevel.warning, 'CSS_LIMIT',
            'G96 apare înaintea unei limite G50 S. Verifică protecția la turație maximă.');
      }
      if (gCodes.any((g) => g == 76)) {
        // Sintaxa Haas G76 întâlnită în programele furnizate: bloc unic.
        for (final required in const ['X', 'Z', 'K', 'D', 'F']) {
          if (!(byLetter[required]?.isNotEmpty ?? false)) {
            add(lineNo, GcodeIssueLevel.error, 'G76_MISSING_$required',
                'Ciclul G76 nu conține parametrul $required.');
          }
        }
        if ((byLetter['K']?.any((v) => v <= 0) ?? false) ||
            (byLetter['D']?.any((v) => v <= 0) ?? false)) {
          add(lineNo, GcodeIssueLevel.error, 'G76_DEPTH',
              'Parametrii K și D ai ciclului G76 trebuie să fie pozitivi.');
        }
      }
      // G53 este non-modal; programele reale din arhivă folosesc și forma
      // `G53 X0.` după un bloc G00. Nu o marcăm eronat dacă există un mod
      // de mișcare explicit sau modal. Fără niciunul, avertizăm.
      if (gCodes.any((g) => g == 53) && modalMotion == null) {
        add(lineNo, GcodeIssueLevel.warning, 'G53_NO_MOTION_MODE',
            'G53 apare fără G00/G01 explicit și fără un mod de mișcare anterior; verifică blocul.');
      }
    }

    if (!seenProgramStart) {
      add(1, GcodeIssueLevel.warning, 'NO_PROGRAM_NUMBER',
          'Nu a fost identificat un antet de program O-număr.');
    }
    if (!hasM30) {
      add(lines.length, GcodeIssueLevel.warning, 'NO_M30',
          'Nu a fost identificat M30 la finalul programului.');
    }

    return GcodeValidationResult(List.unmodifiable(issues));
  }
}
