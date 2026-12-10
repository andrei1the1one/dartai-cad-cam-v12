/// Interfață comună pentru postprocesoarele de strung.
///
/// Fiecare metodă întoarce text G-code gata de concatenat (cu \n la final).
/// Postprocesorul NU decide strategia de așchiere, doar formatează comenzile
/// în dialectul mașinii.
abstract class CncPostProcessor {
  String get machineName;

  /// Antet program: început de fișier, număr program, comentariu.
  String programStart({required String programNumber, String? comment});

  /// Schimb de sculă urmat de prinderea de origine și viteza de așchiere.
  String toolChange({
    required int tool,
    required int offset,
    String? comment,
    String workOffset = 'G54',
  });

  /// Viteză de așchiere constantă (G96) cu limită de turație (G50).
  String constantSurfaceSpeed({
    required double surfaceSpeedMPerMin,
    required double maxRpm,
    bool reverse = false,
  });

  /// Turație constantă (G97), folosită de exemplu la filetare.
  String constantRpm({required double rpm, bool reverse = false});

  String rapid({double? x, double? z});
  String linear({double? x, double? z, required double feed});

  /// Ciclu de filetare G76 pe două blocuri.
  String threadCycle({
    required double endX,
    required double endZ,
    required double pitch,
    required double threadDepth,
    required double firstCut,
  });

  String coolant({required bool on});

  /// Oprire arbore (M05).
  String spindleStop();

  /// Retragere în poziție sigură la schimbul de sculă.
  String retractToSafe();

  /// Oprire opțională (M01).
  String optionalStop();

  String programEnd();
}
