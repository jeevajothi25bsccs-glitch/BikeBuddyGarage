import 'package:material_ui/material_ui.dart';

enum VehicleType {
  motorcycle('Motorcycle', Icons.two_wheeler),
  scooter('Scooter', Icons.electric_scooter);

  const VehicleType(this.label, this.icon);

  final String label;
  final IconData icon;

  static VehicleType fromName(String value) =>
      VehicleType.values.firstWhere(
        (VehicleType type) => type.name == value,
        orElse: () => VehicleType.motorcycle,
      );
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.makeModel,
    required this.year,
    required this.engineCc,
    required this.plateNumber,
    required this.odometerKm,
    required this.avgDailyKm,
    required this.frontTyrePsi,
    required this.rearTyrePsi,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final VehicleType type;
  final String makeModel;
  final int year;
  final int engineCc;
  final String plateNumber;
  final double odometerKm;
  final double avgDailyKm;
  final int frontTyrePsi;
  final int rearTyrePsi;
  final DateTime updatedAt;

  String get subtitle => '$year $makeModel · ${engineCc}cc';

  Vehicle copyWith({
    String? id,
    String? name,
    VehicleType? type,
    String? makeModel,
    int? year,
    int? engineCc,
    String? plateNumber,
    double? odometerKm,
    double? avgDailyKm,
    int? frontTyrePsi,
    int? rearTyrePsi,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      makeModel: makeModel ?? this.makeModel,
      year: year ?? this.year,
      engineCc: engineCc ?? this.engineCc,
      plateNumber: plateNumber ?? this.plateNumber,
      odometerKm: odometerKm ?? this.odometerKm,
      avgDailyKm: avgDailyKm ?? this.avgDailyKm,
      frontTyrePsi: frontTyrePsi ?? this.frontTyrePsi,
      rearTyrePsi: rearTyrePsi ?? this.rearTyrePsi,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'type': type.name,
        'makeModel': makeModel,
        'year': year,
        'engineCc': engineCc,
        'plateNumber': plateNumber,
        'odometerKm': odometerKm,
        'avgDailyKm': avgDailyKm,
        'frontTyrePsi': frontTyrePsi,
        'rearTyrePsi': rearTyrePsi,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: json['id'] as String,
        name: json['name'] as String,
        type: VehicleType.fromName(json['type'] as String? ?? 'motorcycle'),
        makeModel: json['makeModel'] as String? ?? '',
        year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
        engineCc: (json['engineCc'] as num?)?.toInt() ?? 150,
        plateNumber: json['plateNumber'] as String? ?? '',
        odometerKm: (json['odometerKm'] as num?)?.toDouble() ?? 0,
        avgDailyKm: (json['avgDailyKm'] as num?)?.toDouble() ?? 25,
        frontTyrePsi: (json['frontTyrePsi'] as num?)?.toInt() ?? 30,
        rearTyrePsi: (json['rearTyrePsi'] as num?)?.toInt() ?? 32,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
