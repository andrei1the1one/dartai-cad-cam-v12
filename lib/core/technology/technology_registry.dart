import 'technology_id.dart';

class TechnologyDescriptor {
  const TechnologyDescriptor({required this.id, required this.axes, required this.description, required this.implemented});
  final TechnologyId id;
  final String axes;
  final String description;
  /// False means the registry entry exists but there is no production CAM kernel yet.
  final bool implemented;
}

class TechnologyRegistry {
  static const all = <TechnologyDescriptor>[
    TechnologyDescriptor(id: TechnologyId.turning, axes: 'X/Z; opțional C/Y și subarbore', description: 'Strunjire exterioară/interioară și filetare', implemented: true),
    TechnologyDescriptor(id: TechnologyId.milling, axes: 'X/Y/Z; 2.5D inițial', description: 'Frezare plană, buzunare și contururi', implemented: false),
    TechnologyDescriptor(id: TechnologyId.machiningCenter, axes: '3–5 axe', description: 'Centre verticale și orizontale', implemented: false),
    TechnologyDescriptor(id: TechnologyId.router, axes: '3–5 axe', description: 'Lemn, plastic și compozite', implemented: false),
    TechnologyDescriptor(id: TechnologyId.plasma, axes: '2D/3D', description: 'Debitare cu plasmă', implemented: false),
    TechnologyDescriptor(id: TechnologyId.laser, axes: '2D/3D', description: 'Debitare și gravare laser', implemented: false),
    TechnologyDescriptor(id: TechnologyId.waterjet, axes: '2D/5 axe', description: 'Debitare cu jet de apă', implemented: false),
    TechnologyDescriptor(id: TechnologyId.edm, axes: '2–5 axe', description: 'EDM cu electrod sau fir', implemented: false),
    TechnologyDescriptor(id: TechnologyId.grinding, axes: '2–5 axe', description: 'Rectificare plană și cilindrică', implemented: false),
    TechnologyDescriptor(id: TechnologyId.gearCutting, axes: '4–6 axe', description: 'Danturare și profilare', implemented: false),
    TechnologyDescriptor(id: TechnologyId.drilling, axes: '2–5 axe', description: 'Găurire, tarodare și alezare', implemented: false),
    TechnologyDescriptor(id: TechnologyId.boring, axes: '3–5 axe', description: 'Alezare de precizie', implemented: false),
    TechnologyDescriptor(id: TechnologyId.swissType, axes: '6+ axe', description: 'Strung cu cap mobil', implemented: false),
    TechnologyDescriptor(id: TechnologyId.millTurn, axes: '5–9+ axe', description: 'Strunjire și frezare combinate', implemented: false),
    TechnologyDescriptor(id: TechnologyId.additive, axes: '3–5 axe', description: 'Fabricație aditivă metalică/polimer', implemented: false),
  ];

  static TechnologyDescriptor byId(TechnologyId id) => all.firstWhere((e) => e.id == id);
  static List<TechnologyDescriptor> get implemented => all.where((e) => e.implemented).toList(growable: false);
}
