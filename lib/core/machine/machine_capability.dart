class MachineCapability {
  const MachineCapability({required this.axes, required this.hasLiveTooling, required this.hasSubSpindle, required this.maxSpindleRpm, required this.controller});
  final Set<String> axes;
  final bool hasLiveTooling;
  final bool hasSubSpindle;
  final int? maxSpindleRpm;
  final String controller;

  Map<String, Object?> toJson() => {
    'axes': axes.toList()..sort(), 'live_tooling': hasLiveTooling,
    'sub_spindle': hasSubSpindle, 'max_spindle_rpm': maxSpindleRpm,
    'controller': controller,
  };
}
