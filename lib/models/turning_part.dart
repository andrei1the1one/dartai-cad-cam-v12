import 'dart:math' as math;

/// Punct al profilului finit: [d] = diametru, [z] = poziție față de față
/// (0 pe față, negativ spre bacuri).
class ProfilePoint {
  const ProfilePoint(this.d, this.z);
  final double d;
  final double z;
}

/// Filet exterior pe un segment cilindric.
class ThreadSpec {
  const ThreadSpec({
    required this.majorDiameter,
    required this.pitch,
    required this.length,
    this.startZ = 0,
  });

  final double majorDiameter;
  final double pitch;
  final double length;

  /// Z unde începe filetul (0 = pe față), filetul merge spre Z negativ.
  final double startZ;
}

/// Filet interior pe un segment cilindric al alezajului.
///
/// Alezajul trebuie realizat la diametrul minor ISO
/// (`majorDiameter - 1.0825 * pitch`); generatorul NU adaugă această trecere,
/// ea trebuie să existe în profilul alezajului.
class InnerThreadSpec {
  const InnerThreadSpec({
    required this.majorDiameter,
    required this.pitch,
    required this.length,
    this.startZ = 0,
  });

  final double majorDiameter;
  final double pitch;
  final double length;

  /// Z unde începe filetul (0 = pe față), filetul merge spre Z negativ.
  final double startZ;

  double get minorDiameter => majorDiameter - 1.0825 * pitch;
}

/// Alezaj interior (v1): profil în trepte, cu diametrul NECRESCĂTOR spre
/// fundul alezajului, pornind dintr-o pre-găurire existentă.
/// Fără contrapante, canale interioare sau prelucrarea fundului.
class BoreSpec {
  const BoreSpec({
    required this.preDrillDiameter,
    required this.profile,
    this.thread,
  });

  /// Diametrul găurii deja existente în semifabricat (introdus de utilizator,
  /// nu citit din desen).
  final double preDrillDiameter;

  /// Profil finit al alezajului, de la față (Z = 0) spre fund: Ø și Z ≤ 0.
  final List<ProfilePoint> profile;
  final InnerThreadSpec? thread;
}

/// Piesă de strunjire: profil exterior monoton + filet exterior opțional,
/// alezaj interior în trepte + filet interior opțional, retezare.
/// Fără degajări, canale sau fundul alezajului.
class TurningPart {
  const TurningPart({
    required this.name,
    required this.material,
    required this.stockDiameter,
    required this.totalLength,
    required this.profile,
    this.thread,
    this.bore,
    this.partOff = false,
  });

  final String name;
  final String material;
  final double stockDiameter;
  final double totalLength;
  final List<ProfilePoint> profile;
  final ThreadSpec? thread;
  final BoreSpec? bore;
  final bool partOff;

  /// Întoarce lista de erori (goală = piesa e acceptată de generator).
  List<String> validate() {
    const eps = 1e-6;
    final e = <String>[];
    if (!stockDiameter.isFinite || stockDiameter <= 0) {
      e.add('Diametrul brutului trebuie să fie finit și pozitiv.');
    }
    if (!totalLength.isFinite || totalLength <= 0) {
      e.add('Lungimea totală trebuie să fie finită și pozitivă.');
    }
    if (profile.length < 2) {
      e.add('Profilul are nevoie de cel puțin 2 puncte.');
      return e;
    }
    if (profile.first.z.abs() > eps) {
      e.add('Primul punct al profilului trebuie să fie pe față (Z = 0).');
    }
    for (var i = 0; i < profile.length; i++) {
      final p = profile[i];
      final n = i + 1;
      if (!p.d.isFinite || !p.z.isFinite) {
        e.add('Punctul $n: coordonatele trebuie să fie numere finite.');
        continue;
      }
      if (p.d <= 0) e.add('Punctul $n: diametrul trebuie să fie pozitiv.');
      if (p.z > eps) e.add('Punctul $n: Z trebuie să fie ≤ 0.');
      if (i > 0 && (p.z - profile[i - 1].z).abs() <= eps &&
          (p.d - profile[i - 1].d).abs() <= eps) {
        e.add('Punctul $n: punct duplicat; elimină coordonata repetată.');
      }
      if (p.d > stockDiameter + eps) {
        e.add('Punctul $n: diametrul depășește brutul.');
      }
      if (i > 0) {
        final prev = profile[i - 1];
        if (p.z > prev.z + eps) {
          e.add('Punctul $n: Z crește față de punctul anterior.');
        }
        if (p.d < prev.d - eps) {
          e.add('Punctul $n: diametrul scade. Degajările, canalele și '
              'profilele cu contrapantă nu sunt acceptate în această versiune.');
        }
      }
    }
    if (profile.last.z < -totalLength - eps) {
      e.add('Profilul depășește lungimea totală a piesei.');
    }
    final t = thread;
    if (t != null) {
      if (!t.majorDiameter.isFinite || t.majorDiameter <= 0 ||
          t.majorDiameter > stockDiameter + eps) {
        e.add('Diametrul major al filetului trebuie să fie finit, pozitiv și să nu depășească brutul.');
      }
      if (!t.pitch.isFinite || t.pitch <= 0) {
        e.add('Pasul filetului trebuie să fie finit și pozitiv.');
      }
      if (!t.length.isFinite || t.length <= 0) {
        e.add('Lungimea filetului trebuie să fie finită și pozitivă.');
      }
      if (!t.startZ.isFinite || t.startZ > eps ||
          t.startZ - t.length < -totalLength - eps) {
        e.add('Poziția și lungimea filetului trebuie să rămână în limitele piesei.');
      }
      var ok = false;
      for (var i = 1; i < profile.length; i++) {
        final a = profile[i - 1];
        final b = profile[i];
        if ((a.d - b.d).abs() < eps &&
            (a.d - t.majorDiameter).abs() < 0.01 &&
            a.z >= t.startZ - eps &&
            b.z <= t.startZ - t.length + eps) {
          ok = true;
        }
      }
      if (!ok) {
        e.add('Filetul trebuie să fie în întregime pe un segment cilindric '
            'al profilului, cu același diametru.');
      }
    }
    if (bore != null) e.addAll(_validateBore(eps));
    return e;
  }

  /// Diametrul profilului la poziția [z]. La trepte verticale întoarce
  /// valoarea maximă sau minimă, după [takeMax] (alegere conservativă).
  static double? _diameterAt(List<ProfilePoint> pts, double z,
      {required bool takeMax}) {
    const eps = 1e-6;
    double? best;
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final hi = math.max(a.z, b.z);
      final lo = math.min(a.z, b.z);
      if (z > hi + eps || z < lo - eps) continue;
      final candidates = (a.z - b.z).abs() <= eps
          ? <double>[a.d, b.d]
          : <double>[a.d + (b.d - a.d) * (z - a.z) / (b.z - a.z)];
      for (final v in candidates) {
        if (best == null) {
          best = v;
        } else {
          best = takeMax ? math.max(best, v) : math.min(best, v);
        }
      }
    }
    return best;
  }

  List<String> _validateBore(double eps) {
    const minWall = 0.5; // mm pe rază: prag de coerență, nu criteriu de rezistență
    final b = bore!;
    final e = <String>[];
    final pre = b.preDrillDiameter;
    if (!pre.isFinite || pre < 3) {
      e.add('Alezaj: diametrul pre-găuririi trebuie să fie finit și ≥ 3 mm '
          '(sculă de alezat + retragere de 2 mm pe diametru).');
      return e;
    }
    final p = b.profile;
    if (p.length < 2) {
      e.add('Alezaj: profilul are nevoie de cel puțin 2 puncte.');
      return e;
    }
    if (p.first.z.abs() > eps) {
      e.add('Alezaj: primul punct trebuie să fie pe față (Z = 0).');
    }
    var finite = true;
    for (var i = 0; i < p.length; i++) {
      final q = p[i];
      final n = i + 1;
      if (!q.d.isFinite || !q.z.isFinite) {
        e.add('Alezaj, punctul $n: coordonatele trebuie să fie numere finite.');
        finite = false;
        continue;
      }
      if (q.d <= 0) e.add('Alezaj, punctul $n: diametrul trebuie să fie pozitiv.');
      if (q.z > eps) e.add('Alezaj, punctul $n: Z trebuie să fie ≤ 0.');
      if (q.d < pre - eps) {
        e.add('Alezaj, punctul $n: diametrul este sub diametrul pre-găuririi.');
      }
      if (i > 0) {
        final prev = p[i - 1];
        if ((q.z - prev.z).abs() <= eps && (q.d - prev.d).abs() <= eps) {
          e.add('Alezaj, punctul $n: punct duplicat.');
        }
        if (q.z > prev.z + eps) {
          e.add('Alezaj, punctul $n: Z crește față de punctul anterior.');
        }
        if (q.d > prev.d + eps) {
          e.add('Alezaj, punctul $n: diametrul crește spre fundul alezajului. '
              'Contrapantele și canalele interioare nu sunt acceptate.');
        }
      }
    }
    if (!finite) return e;
    if (p.last.z < -totalLength - eps) {
      e.add('Alezajul depășește lungimea piesei.');
    }
    if (p.first.d > stockDiameter - 2 * minWall + eps) {
      e.add('Alezaj: diametrul maxim lasă un perete sub $minWall mm pe rază.');
    }

    // Peretele rămas, verificat la toate punctele de frângere din ambele profile.
    final zs = <double>{
      ...p.map((q) => q.z),
      ...profile.map((q) => q.z).where((z) => z >= p.last.z - eps && z <= eps),
    };
    for (final z in zs) {
      final bd = _diameterAt(p, z, takeMax: true);
      if (bd == null) continue;
      final od = _diameterAt(profile, z, takeMax: false) ?? stockDiameter;
      if (bd > od - 2 * minWall + eps) {
        e.add('Alezaj: la Z=${z.toStringAsFixed(3)} peretele rămas este sub '
            '$minWall mm pe rază sau negativ (alezaj Ø${bd.toStringAsFixed(3)}, '
            'exterior Ø${od.toStringAsFixed(3)}).');
        break;
      }
    }

    final t = b.thread;
    if (t != null) {
      if (!t.majorDiameter.isFinite || t.majorDiameter <= 0 ||
          t.majorDiameter >= stockDiameter) {
        e.add('Filet interior: diametrul nominal trebuie să fie finit, pozitiv '
            'și mai mic decât brutul.');
      }
      if (!t.pitch.isFinite || t.pitch <= 0) {
        e.add('Filet interior: pasul trebuie să fie finit și pozitiv.');
      }
      if (!t.length.isFinite || t.length <= 0) {
        e.add('Filet interior: lungimea trebuie să fie finită și pozitivă.');
      }
      if (!t.startZ.isFinite || t.startZ > eps ||
          t.startZ - t.length < -totalLength - eps) {
        e.add('Filet interior: poziția și lungimea trebuie să rămână în piesă.');
      }
      if (t.majorDiameter.isFinite && t.pitch.isFinite && t.pitch > 0) {
        final minor = t.minorDiameter;
        if (minor < pre - eps) {
          e.add('Filet interior: diametrul minor (${minor.toStringAsFixed(3)}) '
              'este sub diametrul pre-găuririi.');
        }
        var ok = false;
        for (var i = 1; i < p.length; i++) {
          final a = p[i - 1];
          final c = p[i];
          if ((a.d - c.d).abs() < eps &&
              (a.d - minor).abs() < 0.01 &&
              a.z >= t.startZ - eps &&
              c.z <= t.startZ - t.length + eps) {
            ok = true;
          }
        }
        if (!ok) {
          e.add('Filet interior: trebuie să fie pe un segment cilindric al '
              'alezajului, realizat la diametrul minor '
              '(${minor.toStringAsFixed(3)} mm).');
        }
      }
    }
    return e;
  }
}
