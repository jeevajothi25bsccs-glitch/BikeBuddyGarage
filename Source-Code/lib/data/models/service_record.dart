import 'service_reminder.dart';

class ServiceRecord {
  const ServiceRecord({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.title,
    required this.performedAt,
    required this.odometerKm,
    required this.cost,
    this.mechanicName,
    this.notes,
    this.brakePadPct,
    this.tyreTreadMm,
    this.tyrePsi,
  });

  final String id;
  final String vehicleId;
  final ServiceCategory category;
  final String title;
  final DateTime performedAt;
  final double odometerKm;
  final double cost;
  final String? mechanicName;
  final String? notes;
  final int? brakePadPct;
  final double? tyreTreadMm;
  final int? tyrePsi;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'vehicleId': vehicleId,
        'category': category.name,
        'title': title,
        'performedAt': performedAt.toIso8601String(),
        'odometerKm': odometerKm,
        'cost': cost,
        'mechanicName': mechanicName,
        'notes': notes,
        'brakePadPct': brakePadPct,
        'tyreTreadMm': tyreTreadMm,
        'tyrePsi': tyrePsi,
      };

  factory ServiceRecord.fromJson(Map<String, dynamic> json) => ServiceRecord(
        id: json['id'] as String,
        vehicleId: json['vehicleId'] as String,
        category: ServiceCategory.fromName(json['category'] as String? ?? ''),
        title: json['title'] as String? ?? 'Service',
        performedAt: DateTime.tryParse(
              json['performedAt'] as String? ?? '',
            ) ??
            DateTime.now(),
        odometerKm: (json['odometerKm'] as num?)?.toDouble() ?? 0,
        cost: (json['cost'] as num?)?.toDouble() ?? 0,
        mechanicName: json['mechanicName'] as String?,
        notes: json['notes'] as String?,
        brakePadPct: (json['brakePadPct'] as num?)?.toInt(),
        tyreTreadMm: (json['tyreTreadMm'] as num?)?.toDouble(),
        tyrePsi: (json['tyrePsi'] as num?)?.toInt(),
      );
}
