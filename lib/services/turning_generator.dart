import '../models/cutting_data.dart';
import '../models/machine_profile.dart';
import '../models/turning_part.dart';
import 'post_processor.dart';
import 'postprocessor_registry.dart';

class GeneratedProgram {
  const GeneratedProgram(this.code, this.warnings);
  final String code;
  final List<String> warnings;
}

CncPostProcessor postProcessorFor(MachineId id) {
  final postId = switch (id) {
    MachineId.haasDs30y => 'haas_ds30y',
    MachineId.victorVturnA26y => 'victor_vturn_a26y_fanuc',
  };
  return PostprocessorRegistry.requireProcessor(postId);
}

/// Generator DETERMINIST de program de strunjire. Nu folosește AI.
/// Ordine: față + degroșare, finisare, filet exterior (opțional), alezaj +
/// filet interior (opțional), retezare (opțional).
class TurningGenerator {
  TurningGenerator(this.post);

  final CncPostProcessor post;

  static const double _zClear = 2.0;
  static const double _eps = 1e-9;

  static String safeText(String s) =>
      s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9 .\-_/]'), ' ').trim();

  GeneratedProgram generate(TurningPart part, CuttingData cd) {
    final errors = <String>[...part.validate(), ...cd.validate()];
    if (errors.isNotEmpty) throw ArgumentError(errors.join('\n'));

    final out = StringBuffer();
    final outerX = part.stockDiameter + 2.0;

    out.write(post.programStart(
      programNumber: cd.programNumber,
      comment: safeText('${part.name} ${part.material}'),
    ));

    // 1) Față + degroșare
    out.write(_tool(cd.rough, cd));
    out.write(post.constantSurfaceSpeed(
        surfaceSpeedMPerMin: cd.roughVc, maxRpm: cd.maxRpm));
    out.write(post.rapid(x: outerX, z: _zClear));
    out.write(post.coolant(on: true));
    out.write(post.rapid(z: 0.0));
    out.write(post.linear(x: -1.0, feed: cd.roughFeed));
    out.write(post.rapid(x: outerX, z: _zClear));
    for (final level in _roughLevels(part, cd)) {
      // allowance este radial (mm pe rază), deci se aplică doar pe X.
      // _zLimit întoarce deja coordonata Z a intersecției cu profilul;
      // adăugarea adaosului la Z ar amesteca două axe și ar deplasa
      // capătul trecerii cu o valoare fără justificare geometrică.
      final zStop = _zLimit(part, level - 2 * cd.allowance);
      if (zStop >= -_eps) continue;
      out.write(post.rapid(x: level, z: _zClear));
      out.write(post.linear(z: zStop, feed: cd.roughFeed));
      out.write(post.linear(x: level + 2.0, feed: cd.roughFeed));
      out.write(post.rapid(z: _zClear));
    }
    out.write(_toolEnd());

    // 2) Finisare pe profil
    out.write(_tool(cd.finish, cd));
    out.write(post.constantSurfaceSpeed(
        surfaceSpeedMPerMin: cd.finishVc, maxRpm: cd.maxRpm));
    out.write(post.rapid(x: outerX, z: _zClear));
    out.write(post.coolant(on: true));
    final first = part.profile.first;
    out.write(post.rapid(x: first.d, z: _zClear));
    out.write(post.linear(z: first.z, feed: cd.finishFeed));
    for (var i = 1; i < part.profile.length; i++) {
      final p = part.profile[i];
      out.write(post.linear(x: p.d, z: p.z, feed: cd.finishFeed));
    }
    out.write(post.linear(x: outerX, feed: cd.finishFeed));
    out.write(_toolEnd());

    // 3) Filet exterior
    final t = part.thread;
    if (t != null) {
      final h = 0.6134 * t.pitch;
      final minor = t.majorDiameter - 2 * h;
      out.write(_tool(cd.thread, cd));
      out.write(post.constantRpm(rpm: cd.threadRpm));
      out.write(post.rapid(x: t.majorDiameter + 4.0, z: t.startZ + 3 * t.pitch));
      out.write(post.coolant(on: true));
      out.write(post.threadCycle(
        endX: minor,
        endZ: t.startZ - t.length,
        pitch: t.pitch,
        threadDepth: h,
        firstCut: cd.threadFirstCut,
      ));
      out.write(post.rapid(x: outerX));
      out.write(_toolEnd());
    }

    // 4) Alezaj interior + filet interior
    final bore = part.bore;
    if (bore != null) _writeBore(out, bore, cd);

    // 5) Retezare
    if (part.partOff) {
      final zPart = -part.totalLength - cd.partOffWidth;
      out.write(_tool(cd.partOff, cd));
      out.write(post.constantSurfaceSpeed(
          surfaceSpeedMPerMin: cd.partOffVc, maxRpm: cd.maxRpm));
      out.write(post.rapid(x: outerX));
      out.write(post.rapid(z: zPart));
      out.write(post.coolant(on: true));
      out.write(post.linear(x: -1.0, feed: cd.partOffFeed));
      out.write(post.rapid(x: outerX));
      out.write(_toolEnd());
    }

    out.write(post.programEnd());

    final warnings = <String>[
      'Program generat automat, NEVERIFICAT. Simulează-l și rulează prima '
          'piesă în single block, cu avansul redus.',
      'Raza vârfului sculei nu este compensată (nu se folosesc G41/G42).',
      'Datele de tăiere sunt valori implicite editabile, nu recomandări '
          'pentru materialul piesei.',
      'Codurile M, poziția de retragere și decalajul de lucru trebuie '
          'validate pe mașină.',
      if (t != null)
        'Filet exterior: adâncimile sunt calculate pentru profil ISO 60°. '
            'Verifică ciclul pe mașină.',
      if (bore != null) ..._boreWarnings(part, bore),
      if (part.partOff)
        'Retezare: poziția Z presupune referința muchiei stângi a sculei. '
            'Verifică lățimea sculei și poziția bacurilor.',
    ];
    return GeneratedProgram(out.toString(), warnings);
  }


  // ---------------------------------------------------------------- alezaj

  void _writeBore(StringBuffer out, BoreSpec bore, CuttingData cd) {
    final pre = bore.preDrillDiameter;
    final prof = bore.profile;
    final first = prof.first;

    out.write(_tool(cd.bore, cd));
    out.write(post.constantSurfaceSpeed(
        surfaceSpeedMPerMin: cd.boreVc, maxRpm: cd.maxRpm));
    // Aproprierea se face în fața feței, apoi în gaura existentă.
    out.write(post.rapid(x: pre - 2.0, z: _zClear));
    out.write(post.coolant(on: true));
    for (final level in _boreLevels(bore, cd)) {
      // Adaosul este radial (pe X, ×2 pe diametru); Z vine din intersecția
      // cu profilul, fără offset suplimentar.
      final zStop = _boreZLimit(prof, level + 2 * cd.allowance);
      if (zStop >= -_eps) continue;
      out.write(post.rapid(x: level, z: _zClear));
      out.write(post.linear(z: zStop, feed: cd.boreFeed));
      out.write(post.linear(x: level - 2.0, feed: cd.boreFeed));
      out.write(post.rapid(z: _zClear));
    }
    out.write(_toolEnd());

    // Finisare alezaj
    out.write(_tool(cd.bore, cd));
    out.write(post.constantSurfaceSpeed(
        surfaceSpeedMPerMin: cd.boreVc, maxRpm: cd.maxRpm));
    out.write(post.rapid(x: pre - 2.0, z: _zClear));
    out.write(post.coolant(on: true));
    out.write(post.rapid(x: first.d, z: _zClear));
    out.write(post.linear(z: first.z, feed: cd.boreFinishFeed));
    for (var i = 1; i < prof.length; i++) {
      final p = prof[i];
      out.write(post.linear(x: p.d, z: p.z, feed: cd.boreFinishFeed));
    }
    out.write(post.linear(x: prof.last.d - 2.0, feed: cd.boreFinishFeed));
    out.write(post.rapid(z: _zClear));
    out.write(_toolEnd());

    // Filet interior
    final t = bore.thread;
    if (t != null) {
      final h = 0.5413 * t.pitch;
      final minor = t.majorDiameter - 2 * h;
      out.write(_tool(cd.innerThread, cd));
      out.write(post.constantRpm(rpm: cd.threadRpm));
      out.write(post.rapid(x: minor - 4.0, z: _zClear));
      out.write(post.coolant(on: true));
      out.write(post.rapid(z: t.startZ + 3 * t.pitch));
      out.write(post.threadCycle(
        endX: t.majorDiameter,
        endZ: t.startZ - t.length,
        pitch: t.pitch,
        threadDepth: h,
        firstCut: cd.threadFirstCut,
      ));
      out.write(post.rapid(z: _zClear));
      out.write(_toolEnd());
    }
  }

  /// Diametrele trecerilor de degroșare a alezajului, crescătoare, de la
  /// pre-găurire spre profil (pași regulați + platourile profilului minus
  /// adaosul), ca să nu rămână material pe trepte.
  List<double> _boreLevels(BoreSpec bore, CuttingData cd) {
    final pre = bore.preDrillDiameter;
    final highest = bore.profile.first.d - 2 * cd.allowance;
    final set = <double>{};
    var x = pre;
    while (true) {
      x += 2 * cd.boreDepth;
      if (x >= highest - _eps) break;
      set.add(_round(x));
    }
    for (final p in bore.profile) {
      final lvl = p.d - 2 * cd.allowance;
      if (lvl > pre + _eps && lvl <= highest + _eps) set.add(_round(lvl));
    }
    if (highest > pre + _eps) set.add(_round(highest));
    return set.toList()..sort();
  }

  /// Z-ul unde diametrul alezajului coboară sub [dx] (profilul este
  /// necrescător spre fund). Dacă nu coboară, întoarce Z-ul ultimului punct.
  double _boreZLimit(List<ProfilePoint> pts, double dx) {
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      if (a.d >= dx - _eps && b.d < dx - _eps) {
        return a.z + (b.z - a.z) * (a.d - dx) / (a.d - b.d);
      }
    }
    return pts.last.z;
  }

  List<String> _boreWarnings(TurningPart part, BoreSpec bore) {
    final through = (bore.profile.last.z + part.totalLength).abs() < 1e-6;
    return [
      'Alezaj: pre-găurirea Ø${bore.preDrillDiameter} trebuie să existe deja '
          'în semifabricat; programul nu găurește.',
      'Alezaj: nu se verifică încăperea barei de alezat (Ø minim, lungime de '
          'ieșire), bacurile sau pinola.',
      if (through)
        'Alezaj străpuns: verifică depășirea sculei în spatele piesei și '
            'ce se află acolo (bacuri, sub-ax, pinolă).'
      else
        'Fundul alezajului nu este prelucrat de această versiune; rămâne '
            'cel al găuririi.',
      if (bore.thread != null)
        'Filet interior: sensul ciclului G76, start Z și valorile K/D/A/P '
            'trebuie verificate în simulare. Diametrul minor vine din profilul '
            'alezajului, nu este adăugat de generator.',
    ];
  }

  String _tool(ToolSlot slot, CuttingData cd) => post.toolChange(
        tool: slot.tool,
        offset: slot.offset,
        comment: safeText(slot.comment),
        workOffset: cd.workOffset,
      );

  String _toolEnd() =>
      post.coolant(on: false) +
      post.spindleStop() +
      post.retractToSafe() +
      post.optionalStop();

  /// Diametrele trecerilor de degroșare: pași regulați + platourile
  /// profilului (diametru + 2 × adaos), ca să nu rămână material pe trepte.
  List<double> _roughLevels(TurningPart part, CuttingData cd) {
    final lowest = part.profile.first.d + 2 * cd.allowance;
    final set = <double>{};
    var x = part.stockDiameter;
    while (true) {
      x -= 2 * cd.roughDepth;
      if (x <= lowest + _eps) break;
      set.add(_round(x));
    }
    for (final p in part.profile) {
      final lvl = p.d + 2 * cd.allowance;
      if (lvl > lowest - _eps && lvl < part.stockDiameter - _eps) {
        set.add(_round(lvl));
      }
    }
    set.add(_round(lowest));
    final levels = set.where((v) => v < part.stockDiameter - _eps).toList()
      ..sort((a, b) => b.compareTo(a));
    return levels;
  }

  static double _round(double v) => (v * 1000).round() / 1000;

  /// Z-ul primului punct unde profilul depășește diametrul [dx]
  /// (sau ultimul Z dacă nu îl depășește niciodată).
  double _zLimit(TurningPart part, double dx) {
    final pts = part.profile;
    if (pts.first.d > dx + _eps) return pts.first.z;
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      if (a.d <= dx + _eps && b.d > dx + _eps) {
        return a.z + (b.z - a.z) * (dx - a.d) / (b.d - a.d);
      }
    }
    return pts.last.z;
  }
}
