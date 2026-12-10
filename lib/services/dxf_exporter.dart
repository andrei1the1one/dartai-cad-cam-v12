import '../models/planar_profile.dart';

/// Export DXF ASCII R12 pentru contururi poligonale 2D (unitate: mm).
/// Exportul nu transformă automat pixeli în milimetri; coordonatele trebuie
/// să provină dintr-o extracție calibrată și verificată.
class DxfExporter {
  const DxfExporter();

  String exportClosedPolyline(PlanarProfile profile, {String layer = 'DARTAI_PROFILE'}) {
    final errors = profile.validate();
    if (errors.isNotEmpty) throw ArgumentError('Profil 2D invalid: ${errors.join(' | ')}');
    if (layer.trim().isEmpty || RegExp(r'[\r\n]').hasMatch(layer)) {
      throw ArgumentError('Numele layerului DXF este invalid.');
    }
    final out = StringBuffer()
      ..writeln('0')..writeln('SECTION')..writeln('2')..writeln('HEADER')
      ..writeln('9')..writeln('\$INSUNITS')..writeln('70')..writeln('4')
      ..writeln('0')..writeln('ENDSEC')
      ..writeln('0')..writeln('SECTION')..writeln('2')..writeln('ENTITIES')
      ..writeln('0')..writeln('POLYLINE')..writeln('8')..writeln(layer)
      ..writeln('66')..writeln('1')..writeln('70')..writeln('1');
    for (final point in profile.points) {
      out.writeln('0'); out.writeln('VERTEX');
      out.writeln('8'); out.writeln(layer);
      out.writeln('10'); out.writeln(_num(point.x));
      out.writeln('20'); out.writeln(_num(point.y));
      out.writeln('30'); out.writeln('0.0');
    }
    out..writeln('0')..writeln('SEQEND')..writeln('0')..writeln('ENDSEC')
      ..writeln('0')..writeln('EOF');
    return out.toString();
  }

  String _num(double value) {
    if (!value.isFinite) throw ArgumentError('Coordonată DXF nenumerică.');
    return value.toStringAsPrecision(12);
  }
}
