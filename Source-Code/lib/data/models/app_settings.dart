import 'package:material_ui/material_ui.dart';

enum AppThemeMode { system, light, dark }

enum DistanceUnit { km, mi }

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.activeVehicleId,
    required this.distanceUnit,
    required this.currencySymbol,
    required this.remindersEnabled,
    required this.defaultLeadKm,
    required this.defaultLeadDays,
    required this.favoriteMechanicIds,
    required this.completedGuideSteps,
  });

  final AppThemeMode themeMode;
  final String activeVehicleId;
  final DistanceUnit distanceUnit;
  final String currencySymbol;
  final bool remindersEnabled;
  final double defaultLeadKm;
  final int defaultLeadDays;
  final List<String> favoriteMechanicIds;
  final Map<String, List<int>> completedGuideSteps;

  String get unitLabel => distanceUnit == DistanceUnit.mi ? 'mi' : 'km';

  ThemeMode get flutterThemeMode => switch (themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? activeVehicleId,
    DistanceUnit? distanceUnit,
    String? currencySymbol,
    bool? remindersEnabled,
    double? defaultLeadKm,
    int? defaultLeadDays,
    List<String>? favoriteMechanicIds,
    Map<String, List<int>>? completedGuideSteps,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      activeVehicleId: activeVehicleId ?? this.activeVehicleId,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      defaultLeadKm: defaultLeadKm ?? this.defaultLeadKm,
      defaultLeadDays: defaultLeadDays ?? this.defaultLeadDays,
      favoriteMechanicIds: favoriteMechanicIds ?? this.favoriteMechanicIds,
      completedGuideSteps: completedGuideSteps ?? this.completedGuideSteps,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeMode': themeMode.name,
        'activeVehicleId': activeVehicleId,
        'distanceUnit': distanceUnit.name,
        'currencySymbol': currencySymbol,
        'remindersEnabled': remindersEnabled,
        'defaultLeadKm': defaultLeadKm,
        'defaultLeadDays': defaultLeadDays,
        'favoriteMechanicIds': favoriteMechanicIds,
        'completedGuideSteps': completedGuideSteps,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawSteps =
        json['completedGuideSteps'] as Map<String, dynamic>? ??
            <String, dynamic>{};
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (AppThemeMode mode) => mode.name == json['themeMode'],
        orElse: () => AppThemeMode.system,
      ),
      activeVehicleId: json['activeVehicleId'] as String? ?? '',
      distanceUnit: DistanceUnit.values.firstWhere(
        (DistanceUnit unit) => unit.name == json['distanceUnit'],
        orElse: () => DistanceUnit.km,
      ),
      currencySymbol: json['currencySymbol'] as String? ?? '₹',
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
      defaultLeadKm: (json['defaultLeadKm'] as num?)?.toDouble() ?? 200,
      defaultLeadDays: (json['defaultLeadDays'] as num?)?.toInt() ?? 7,
      favoriteMechanicIds: (json['favoriteMechanicIds'] as List<dynamic>? ??
              <dynamic>[])
          .map((dynamic e) => e.toString())
          .toList(),
      completedGuideSteps: rawSteps.map(
        (String key, dynamic value) => MapEntry<String, List<int>>(
          key,
          (value as List<dynamic>? ?? <dynamic>[])
              .map((dynamic e) => (e as num).toInt())
              .toList(),
        ),
      ),
    );
  }
}
