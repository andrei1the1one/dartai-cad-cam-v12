class CncProject {
  const CncProject({
    required this.id,
    required this.name,
    required this.machineId,
    required this.createdAt,
    required this.updatedAt,
    this.gCode = '',
  });

  final String id;
  final String name;
  final String machineId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String gCode;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'machineId': machineId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'gCode': gCode,
      };

  factory CncProject.fromJson(Map<String, dynamic> json) {
    return CncProject(
      id: json['id'] as String,
      name: json['name'] as String,
      machineId: json['machineId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      gCode: (json['gCode'] as String?) ?? '',
    );
  }

  CncProject copyWith({
    String? name,
    String? machineId,
    DateTime? updatedAt,
    String? gCode,
  }) {
    return CncProject(
      id: id,
      name: name ?? this.name,
      machineId: machineId ?? this.machineId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      gCode: gCode ?? this.gCode,
    );
  }
}
