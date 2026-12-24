import 'package:material_ui/material_ui.dart';

enum ServiceCategory {
  chainLube('Chain lubrication', Icons.settings_suggest),
  oilChange('Engine oil change', Icons.oil_barrel),
  brakeCheck('Brake check', Icons.pedal_bike),
  tyreHealth('Tyre health', Icons.tire_repair),
  general('General service', Icons.build_circle);

  const ServiceCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static ServiceCategory fromName(String value) =>
      ServiceCategory.values.firstWhere(
        (ServiceCategory category) => category.name == value,
        orElse: () => ServiceCategory.general,
      );
}

class ServiceReminder {
  const ServiceReminder({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.title,
    this.intervalKm,
    this.intervalDays,
    required this.lastServiceKm,
    required this.lastServiceDate,
    required this.leadKm,
    required this.leadDays,
    this.isActive = true,
  });

  final String id;
  final String vehicleId;
  final ServiceCategory category;
  final String title;
  final double? intervalKm;
  final int? intervalDays;
  final double lastServiceKm;
  final DateTime lastServiceDate;
  final double leadKm;
  final int leadDays;
  final bool isActive;

  bool get hasTrigger => intervalKm != null || intervalDays != null;

  ServiceReminder copyWith({
    String? id,
    String? vehicleId,
    ServiceCategory? category,
    String? title,
    double? intervalKm,
    bool clearIntervalKm = false,
    int? intervalDays,
    bool clearIntervalDays = false,
    double? lastServiceKm,
    DateTime? lastServiceDate,
    double? leadKm,
    int? leadDays,
    bool? isActive,
  }) {
    return ServiceReminder(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      category: category ?? this.category,
      title: title ?? this.title,
      intervalKm:
          clearIntervalKm ? null : (intervalKm ?? this.intervalKm),
      intervalDays:
          clearIntervalDays ? null : (intervalDays ?? this.intervalDays),
      lastServiceKm: lastServiceKm ?? this.lastServiceKm,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      leadKm: leadKm ?? this.leadKm,
      leadDays: leadDays ?? this.leadDays,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'vehicleId': vehicleId,
        'category': category.name,
        'title': title,
        'intervalKm': intervalKm,
        'intervalDays': intervalDays,
        'lastServiceKm': lastServiceKm,
        'lastServiceDate': lastServiceDate.toIso8601String(),
        'leadKm': leadKm,
        'leadDays': leadDays,
        'isActive': isActive,
      };

  factory ServiceReminder.fromJson(Map<String, dynamic> json) =>
      ServiceReminder(
        id: json['id'] as String,
        vehicleId: json['vehicleId'] as String,
        category: ServiceCategory.fromName(json['category'] as String? ?? ''),
        title: json['title'] as String? ?? 'Service',
        intervalKm: (json['intervalKm'] as num?)?.toDouble(),
        intervalDays: (json['intervalDays'] as num?)?.toInt(),
        lastServiceKm: (json['lastServiceKm'] as num?)?.toDouble() ?? 0,
        lastServiceDate: DateTime.tryParse(
              json['lastServiceDate'] as String? ?? '',
            ) ??
            DateTime.now(),
        leadKm: (json['leadKm'] as num?)?.toDouble() ?? 200,
        leadDays: (json['leadDays'] as num?)?.toInt() ?? 7,
        isActive: json['isActive'] as bool? ?? true,
      );
}
