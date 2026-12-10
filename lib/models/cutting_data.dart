class ToolSlot {
  const ToolSlot({
    required this.tool,
    required this.offset,
    required this.comment,
  });

  final int tool;
  final int offset;
  final String comment;
}

/// Date de tăiere și scule. Valorile implicite sunt doar un punct de pornire
/// editabil, NU recomandări pentru un material anume.
class CuttingData {
  const CuttingData({
    this.rough = const ToolSlot(tool: 1, offset: 1, comment: 'DEGROSARE'),
    this.finish = const ToolSlot(tool: 2, offset: 2, comment: 'FINISARE'),
    this.thread = const ToolSlot(tool: 3, offset: 3, comment: 'FILETARE'),
    this.partOff = const ToolSlot(tool: 4, offset: 4, comment: 'RETEZARE'),
    this.bore = const ToolSlot(tool: 5, offset: 5, comment: 'ALEZARE'),
    this.innerThread =
        const ToolSlot(tool: 6, offset: 6, comment: 'FILET INTERIOR'),
    this.roughVc = 200,
    this.roughFeed = 0.25,
    this.roughDepth = 2.0,
    this.allowance = 0.3,
    this.finishVc = 220,
    this.finishFeed = 0.1,
    this.maxRpm = 2000,
    this.threadRpm = 500,
    this.threadFirstCut = 0.2,
    this.partOffVc = 120,
    this.partOffFeed = 0.08,
    this.partOffWidth = 3.0,
    this.boreVc = 150,
    this.boreFeed = 0.15,
    this.boreFinishFeed = 0.08,
    this.boreDepth = 1.0,
    this.programNumber = '1000',
    this.workOffset = 'G54',
  });

  final ToolSlot rough;
  final ToolSlot finish;
  final ToolSlot thread;
  final ToolSlot partOff;
  final ToolSlot bore;
  final ToolSlot innerThread;

  /// Viteză de așchiere (m/min), avans (mm/rot), adâncime radială pe trecere
  /// (mm) și adaos de finisare pe rază (mm).
  final double roughVc;
  final double roughFeed;
  final double roughDepth;
  final double allowance;
  final double finishVc;
  final double finishFeed;
  final double maxRpm;
  final double threadRpm;
  final double threadFirstCut;
  final double partOffVc;
  final double partOffFeed;
  final double partOffWidth;

  /// Alezare: Vc (m/min), avans degroșare/finisare (mm/rot) și adâncime
  /// radială pe trecere (mm). Folosite doar dacă piesa are alezaj.
  final double boreVc;
  final double boreFeed;
  final double boreFinishFeed;
  final double boreDepth;
  final String programNumber;
  final String workOffset;

  /// Verificări de domeniu pentru a respinge date incomplete sau imposibile.
  /// Nu certifică regimurile de așchiere pentru material/sculă/mașină.
  List<String> validate() {
    final errors = <String>[];
    void positive(String label, double value) {
      if (!value.isFinite || value <= 0) {
        errors.add('$label trebuie să fie finit și pozitiv.');
      }
    }
    void nonNegative(String label, double value) {
      if (!value.isFinite || value < 0) {
        errors.add('$label trebuie să fie finit și nenegativ.');
      }
    }
    void tool(String label, ToolSlot slot) {
      if (slot.tool < 1 || slot.tool > 99) {
        errors.add('$label: numărul sculei trebuie să fie între 1 și 99.');
      }
      if (slot.offset < 1 || slot.offset > 99) {
        errors.add('$label: corecția trebuie să fie între 1 și 99.');
      }
      if (slot.comment.trim().isEmpty) {
        errors.add('$label: descrierea sculei nu poate fi goală.');
      }
    }

    tool('Degroșare', rough);
    tool('Finisare', finish);
    tool('Filetare', thread);
    tool('Retezare', partOff);
    tool('Alezare', bore);
    tool('Filet interior', innerThread);
    positive('Vc degroșare', roughVc);
    positive('Avans degroșare', roughFeed);
    positive('Adâncime degroșare', roughDepth);
    nonNegative('Adaos finisare', allowance);
    positive('Vc finisare', finishVc);
    positive('Avans finisare', finishFeed);
    positive('Turație maximă', maxRpm);
    positive('Turație filetare', threadRpm);
    positive('Prima trecere filet', threadFirstCut);
    positive('Vc retezare', partOffVc);
    positive('Avans retezare', partOffFeed);
    positive('Lățime cuțit retezare', partOffWidth);
    positive('Vc alezare', boreVc);
    positive('Avans degroșare alezaj', boreFeed);
    positive('Avans finisare alezaj', boreFinishFeed);
    positive('Adâncime alezare', boreDepth);
    if (!RegExp(r'^[1-9][0-9]{0,4}$').hasMatch(programNumber)) {
      errors.add('Numărul programului trebuie să conțină 1–5 cifre, fără zero inițial.');
    }
    if (!RegExp(r'^G5[4-9]$').hasMatch(workOffset)) {
      errors.add('Originea de lucru trebuie să fie G54, G55, G56, G57, G58 sau G59.');
    }
    return errors;
  }
}
