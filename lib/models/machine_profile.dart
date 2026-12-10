enum MachineId { haasDs30y, victorVturnA26y }

class MachineProfile {
  const MachineProfile({
    required this.id,
    required this.name,
    required this.controller,
    required this.machineType,
    required this.hasYAxis,
    required this.hasLiveTooling,
    required this.hasSubSpindle,
    required this.notes,
  });

  final MachineId id;
  final String name;
  final String controller;
  final String machineType;
  final bool hasYAxis;
  final bool hasLiveTooling;
  final bool hasSubSpindle;
  final String notes;

  static const List<MachineProfile> supported = [
    MachineProfile(
      id: MachineId.haasDs30y,
      name: 'Haas DS-30Y',
      controller: 'Haas control',
      machineType: 'Strung CNC cu axa Y',
      hasYAxis: true,
      hasLiveTooling: true,
      hasSubSpindle: true,
      notes: 'Profil inițial. Configurația exactă și codurile M se validează '
          'cu manualul și opțiunile mașinii.',
    ),
    MachineProfile(
      id: MachineId.victorVturnA26y,
      name: 'Victor Vturn A26Y',
      controller: 'Fanuc 0i-TF',
      machineType: 'Strung CNC cu axa Y',
      hasYAxis: true,
      hasLiveTooling: true,
      hasSubSpindle: false,
      notes: 'Profil inițial bazat pe programul exemplu furnizat. '
          'Codurile M specifice Victor rămân neverificate.',
    ),
  ];

  String get idValue => id.name;

  static MachineProfile? fromId(String value) {
    for (final profile in supported) {
      if (profile.id.name == value) return profile;
    }
    return null;
  }
}
