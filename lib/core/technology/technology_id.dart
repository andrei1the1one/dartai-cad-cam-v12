enum TechnologyId {
  turning, milling, machiningCenter, router, plasma, laser, waterjet, edm,
  grinding, gearCutting, drilling, boring, swissType, millTurn, additive,
}

extension TechnologyIdLabel on TechnologyId {
  String get label => switch (this) {
    TechnologyId.turning => 'Strunjire CNC',
    TechnologyId.milling => 'Frezare CNC',
    TechnologyId.machiningCenter => 'Centru de prelucrare',
    TechnologyId.router => 'Router CNC',
    TechnologyId.plasma => 'Debitare plasmă',
    TechnologyId.laser => 'Debitare laser',
    TechnologyId.waterjet => 'Debitare waterjet',
    TechnologyId.edm => 'Eroziune electrică',
    TechnologyId.grinding => 'Rectificare',
    TechnologyId.gearCutting => 'Danturare',
    TechnologyId.drilling => 'Găurire',
    TechnologyId.boring => 'Alezare',
    TechnologyId.swissType => 'Swiss-Type',
    TechnologyId.millTurn => 'Mill-Turn',
    TechnologyId.additive => 'Fabricație aditivă',
  };
}
