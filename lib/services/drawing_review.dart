import '../models/turning_part.dart';
import 'drawing_extractor.dart';

enum ReviewSeverity { blocking, warning, info }

class DrawingFinding {
  const DrawingFinding({
    required this.code,
    required this.severity,
    required this.message,
  });

  final String code;
  final ReviewSeverity severity;
  final String message;
}

/// Deterministic quality gate between AI extraction and CAM generation.
/// It does not repair, interpolate, or infer missing drawing dimensions.
class DrawingReview {
  const DrawingReview._(this.findings);

  final List<DrawingFinding> findings;

  bool get canProceedToCam =>
      findings.every((f) => f.severity != ReviewSeverity.blocking);

  int get blockingCount =>
      findings.where((f) => f.severity == ReviewSeverity.blocking).length;

  int get warningCount =>
      findings.where((f) => f.severity == ReviewSeverity.warning).length;

  static DrawingReview inspect(ExtractionResult result) {
    final findings = <DrawingFinding>[];
    void add(String code, ReviewSeverity severity, String message) {
      findings.add(DrawingFinding(
        code: code,
        severity: severity,
        message: message,
      ));
    }

    if (result.stockDiameter == null) {
      add('stock_missing', ReviewSeverity.blocking,
          'Diametrul semifabricatului nu este identificat. Introdu-l manual din desen sau din fișa semifabricatului.');
    } else if (!result.stockDiameter!.isFinite || result.stockDiameter! <= 0) {
      add('stock_invalid', ReviewSeverity.blocking,
          'Diametrul semifabricatului nu este o valoare finită și pozitivă.');
    }

    if (result.totalLength == null) {
      add('length_missing', ReviewSeverity.blocking,
          'Lungimea totală nu este identificată. Nu va fi estimată automat.');
    } else if (!result.totalLength!.isFinite || result.totalLength! <= 0) {
      add('length_invalid', ReviewSeverity.blocking,
          'Lungimea totală nu este o valoare finită și pozitivă.');
    }

    final profile = result.profile;
    if (profile.length < 2) {
      add('profile_incomplete', ReviewSeverity.blocking,
          'Profilul exterior are mai puțin de două puncte și nu poate defini o piesă.');
    } else {
      if (profile.first.z.abs() > 1e-6) {
        add('profile_origin', ReviewSeverity.blocking,
            'Primul punct al profilului exterior nu este la Z=0.');
      }
      for (var i = 0; i < profile.length; i++) {
        final p = profile[i];
        if (!p.d.isFinite || !p.z.isFinite || p.d <= 0 || p.z > 1e-6) {
          add('profile_point_${i + 1}', ReviewSeverity.blocking,
              'Punctul exterior ${i + 1} are coordonate invalide sau Z pozitiv.');
          continue;
        }
        if (i > 0) {
          final previous = profile[i - 1];
          if (p.z > previous.z + 1e-6) {
            add('profile_order_${i + 1}', ReviewSeverity.blocking,
                'Ordinea punctelor exterioare nu avansează spre Z negativ.');
          }
          if (p.d < previous.d - 1e-6) {
            add('profile_undercut_${i + 1}', ReviewSeverity.blocking,
                'Profilul exterior conține o scădere de diametru; această versiune nu acceptă degajări sau contrapante.');
          }
          if ((p.d - previous.d).abs() < 1e-6 &&
              (p.z - previous.z).abs() < 1e-6) {
            add('profile_duplicate_${i + 1}', ReviewSeverity.warning,
                'Profilul conține un punct duplicat.');
          }
        }
        final stock = result.stockDiameter;
        if (stock != null && stock.isFinite && p.d > stock + 1e-6) {
          add('profile_exceeds_stock_${i + 1}', ReviewSeverity.blocking,
              'Punctul exterior ${i + 1} depășește diametrul semifabricatului.');
        }
        final length = result.totalLength;
        if (length != null && length.isFinite && p.z < -length - 1e-6) {
          add('profile_exceeds_length_${i + 1}', ReviewSeverity.blocking,
              'Punctul exterior ${i + 1} depășește lungimea totală declarată.');
        }
      }
    }

    if (result.boreProfile.isNotEmpty) {
      final bore = result.boreProfile;
      if (bore.length < 2 || bore.first.z.abs() > 1e-6) {
        add('bore_incomplete', ReviewSeverity.blocking,
            'Alezajul identificat nu are un profil valid pornind din Z=0.');
      }
      for (var i = 0; i < bore.length; i++) {
        final p = bore[i];
        if (!p.d.isFinite || !p.z.isFinite || p.d <= 0 || p.z > 1e-6) {
          add('bore_point_${i + 1}', ReviewSeverity.blocking,
              'Punctul de alezaj ${i + 1} are coordonate invalide sau Z pozitiv.');
          continue;
        }
        if (i > 0) {
          final previous = bore[i - 1];
          if (p.z > previous.z + 1e-6 || p.d > previous.d + 1e-6) {
            add('bore_shape_${i + 1}', ReviewSeverity.blocking,
                'Alezajul conține o geometrie neacceptată de profilul simplificat în trepte.');
          }
        }
        final stock = result.stockDiameter;
        if (stock != null && stock.isFinite && p.d >= stock) {
          add('bore_exceeds_stock_${i + 1}', ReviewSeverity.blocking,
              'Diametrul alezajului este egal sau mai mare decât semifabricatul.');
        }
      }
      add('bore_wall_check', ReviewSeverity.warning,
          'Grosimea peretelui dintre alezaj și exterior trebuie verificată geometric înainte de CAM.');
    }

    if (result.thread != null && result.profile.length < 2) {
      add('thread_without_profile', ReviewSeverity.blocking,
          'Filetul exterior a fost extras fără un profil exterior suficient.');
    }
    if (result.innerThread != null && result.boreProfile.length < 2) {
      add('inner_thread_without_bore', ReviewSeverity.blocking,
          'Filetul interior a fost extras fără un profil de alezaj suficient.');
    }

    for (final item in result.unreadable) {
      add('unreadable_dimension', ReviewSeverity.warning,
          'Element necitit în desen: $item');
    }
    for (final item in result.notes) {
      add('drawing_note', ReviewSeverity.info, item);
    }

    if (findings.isEmpty) {
      add('basic_checks_passed', ReviewSeverity.info,
          'Verificările structurale de bază au trecut. Acest rezultat nu înlocuiește verificarea desenului, a modelului CAD, a sculelor sau simularea CNC.');
    }

    return DrawingReview._(List.unmodifiable(findings));
  }
}
