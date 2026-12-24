import 'dart:convert';

import '../models/app_settings.dart';
import '../models/service_record.dart';
import '../models/service_reminder.dart';
import '../models/vehicle.dart';
import '../seed/seed_data.dart';
import 'local_storage_service.dart';

/// Complete offline snapshot persisted as a single versioned JSON document.
class GarageState {
  const GarageState({
    required this.vehicles,
    required this.reminders,
    required this.records,
    required this.settings,
  });

  final List<Vehicle> vehicles;
  final List<ServiceReminder> reminders;
  final List<ServiceRecord> records;
  final AppSettings settings;

  GarageState copyWith({
    List<Vehicle>? vehicles,
    List<ServiceReminder>? reminders,
    List<ServiceRecord>? records,
    AppSettings? settings,
  }) {
    return GarageState(
      vehicles: vehicles ?? this.vehicles,
      reminders: reminders ?? this.reminders,
      records: records ?? this.records,
      settings: settings ?? this.settings,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': 1,
        'vehicles': vehicles.map((Vehicle v) => v.toJson()).toList(),
        'reminders': reminders.map((ServiceReminder r) => r.toJson()).toList(),
        'records': records.map((ServiceRecord r) => r.toJson()).toList(),
        'settings': settings.toJson(),
      };

  factory GarageState.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawVehicles = json['vehicles'] as List<dynamic>? ?? <dynamic>[];
    final List<dynamic> rawReminders = json['reminders'] as List<dynamic>? ?? <dynamic>[];
    final List<dynamic> rawRecords = json['records'] as List<dynamic>? ?? <dynamic>[];
    final Map<String, dynamic> rawSettings =
        json['settings'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return GarageState(
      vehicles: rawVehicles
          .map((dynamic e) => Vehicle.fromJson(e as Map<String, dynamic>))
          .toList(),
      reminders: rawReminders
          .map((dynamic e) => ServiceReminder.fromJson(e as Map<String, dynamic>))
          .toList(),
      records: rawRecords
          .map((dynamic e) => ServiceRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      settings: AppSettings.fromJson(rawSettings),
    );
  }
}

class GarageRepository {
  GarageRepository(this._store, {DateTime? now})
      : _now = now ?? DateTime.now();

  static const String storageKey = 'bike_buddy_garage_state_v1';

  final KeyValueStore _store;
  final DateTime _now;

  Future<GarageState> load() async {
    final String? raw = await _store.read(storageKey);
    if (raw == null || raw.isEmpty) {
      final GarageState seed = _seed();
      await save(seed);
      return seed;
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      final GarageState state = GarageState.fromJson(decoded);
      if (state.vehicles.isEmpty) return _seed();
      return state;
    } on FormatException {
      return _seed();
    } on TypeError {
      return _seed();
    }
  }

  Future<void> save(GarageState state) async {
    await _store.write(storageKey, jsonEncode(state.toJson()));
  }

  Future<GarageState> reset() async {
    final GarageState seed = _seed();
    await save(seed);
    return seed;
  }

  GarageState _seed() {
    final GarageSeed seed = SeedData.build(now: _now);
    return GarageState(
      vehicles: seed.vehicles,
      reminders: seed.reminders,
      records: seed.records,
      settings: seed.settings,
    );
  }
}
