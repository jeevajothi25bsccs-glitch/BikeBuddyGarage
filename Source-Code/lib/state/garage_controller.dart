import 'package:flutter/foundation.dart';

import '../data/models/app_settings.dart';
import '../data/models/how_to_guide.dart';
import '../data/models/mechanic.dart';
import '../data/models/service_record.dart';
import '../data/models/service_reminder.dart';
import '../data/models/vehicle.dart';
import '../data/repositories/garage_repository.dart';
import '../data/seed/seed_data.dart';

/// Single ChangeNotifier coordinating offline state, derived reminders and persistence.
class GarageController extends ChangeNotifier {
  GarageController(this._repository) {
    load();
  }

  final GarageRepository _repository;
  GarageState _state = const GarageState(
    vehicles: <Vehicle>[],
    reminders: <ServiceReminder>[],
    records: <ServiceRecord>[],
    settings: AppSettings(
      themeMode: AppThemeMode.system,
      activeVehicleId: '',
      distanceUnit: DistanceUnit.km,
      currencySymbol: '₹',
      remindersEnabled: true,
      defaultLeadKm: 200,
      defaultLeadDays: 7,
      favoriteMechanicIds: <String>[],
      completedGuideSteps: <String, List<int>>{},
    ),
  );
  bool _loaded = false;
  String? lastError;

  GarageState get state => _state;
  bool get loaded => _loaded;
  List<Vehicle> get vehicles => _state.vehicles;
  List<ServiceRecord> get records => _state.records;
  AppSettings get settings => _state.settings;

  List<ServiceReminder> get allReminders => _state.reminders;

  Vehicle? get activeVehicle {
    if (_state.vehicles.isEmpty) return null;
    for (final Vehicle vehicle in _state.vehicles) {
      if (vehicle.id == _state.settings.activeVehicleId) return vehicle;
    }
    return _state.vehicles.first;
  }

  Vehicle? vehicleById(String id) {
    for (final Vehicle vehicle in _state.vehicles) {
      if (vehicle.id == id) return vehicle;
    }
    return null;
  }

  List<ServiceReminder> remindersFor(String vehicleId) => _state.reminders
      .where((ServiceReminder r) => r.vehicleId == vehicleId)
      .toList();

  List<ServiceRecord> recordsFor(String vehicleId) {
    final List<ServiceRecord> result = _state.records
        .where((ServiceRecord r) => r.vehicleId == vehicleId)
        .toList();
    result.sort((ServiceRecord a, ServiceRecord b) =>
        b.performedAt.compareTo(a.performedAt));
    return result;
  }

  double totalSpendFor(String vehicleId) => recordsFor(vehicleId)
      .fold<double>(0, (double sum, ServiceRecord r) => sum + r.cost);

  List<HowToGuide> get guides => SeedData.guides;
  List<Mechanic> get mechanics => SeedData.mechanics;

  Future<void> load() async {
    try {
      _state = await _repository.load();
      lastError = null;
    } catch (error) {
      lastError = error.toString();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist(GarageState next) async {
    _state = next;
    notifyListeners();
    try {
      await _repository.save(next);
      lastError = null;
    } catch (error) {
      lastError = error.toString();
      notifyListeners();
    }
  }

  void setActiveVehicle(String vehicleId) {
    if (vehicleById(vehicleId) == null) return;
    _persist(_state.copyWith(
      settings: _state.settings.copyWith(activeVehicleId: vehicleId),
    ));
  }

  void addVehicle(Vehicle vehicle) {
    final List<Vehicle> next = <Vehicle>[..._state.vehicles, vehicle];
    final List<ServiceReminder> nextReminders = <ServiceReminder>[
      ..._state.reminders,
      ..._defaultRemindersFor(vehicle),
    ];
    _persist(_state.copyWith(
      vehicles: next,
      reminders: nextReminders,
      settings: _state.settings.copyWith(activeVehicleId: vehicle.id),
    ));
  }

  void updateVehicle(Vehicle vehicle) {
    final List<Vehicle> next = _state.vehicles
        .map((Vehicle v) => v.id == vehicle.id ? vehicle : v)
        .toList();
    _persist(_state.copyWith(vehicles: next));
  }

  void deleteVehicle(String vehicleId) {
    if (_state.vehicles.length <= 1) return;
    final List<Vehicle> nextVehicles = _state.vehicles
        .where((Vehicle v) => v.id != vehicleId)
        .toList();
    final String nextActiveId =
        _state.settings.activeVehicleId == vehicleId
            ? nextVehicles.first.id
            : _state.settings.activeVehicleId;
    _persist(_state.copyWith(
      vehicles: nextVehicles,
      reminders: _state.reminders
          .where((ServiceReminder r) => r.vehicleId != vehicleId)
          .toList(),
      records: _state.records
          .where((ServiceRecord r) => r.vehicleId != vehicleId)
          .toList(),
      settings: _state.settings.copyWith(activeVehicleId: nextActiveId),
    ));
  }

  void updateOdometer(double newKm, {String? vehicleId}) {
    final String targetId = vehicleId ?? activeVehicle?.id ?? '';
    if (targetId.isEmpty || newKm < 0) return;
    final List<Vehicle> next = _state.vehicles.map((Vehicle v) {
      if (v.id != targetId) return v;
      return v.copyWith(
        odometerKm: newKm,
        updatedAt: DateTime.now(),
      );
    }).toList();
    _persist(_state.copyWith(vehicles: next));
  }

  void logService(ServiceRecord record) {
    final List<ServiceRecord> nextRecords = <ServiceRecord>[
      record,
      ..._state.records,
    ];
    final List<Vehicle> nextVehicles = _state.vehicles.map((Vehicle v) {
      if (v.id != record.vehicleId || record.odometerKm <= v.odometerKm) {
        return v;
      }
      return v.copyWith(
        odometerKm: record.odometerKm,
        updatedAt: DateTime.now(),
      );
    }).toList();

    bool matched = false;
    final List<ServiceReminder> nextReminders =
        _state.reminders.map((ServiceReminder reminder) {
      if (reminder.vehicleId == record.vehicleId &&
          reminder.category == record.category &&
          !matched) {
        matched = true;
        return reminder.copyWith(
          lastServiceKm: record.odometerKm,
          lastServiceDate: record.performedAt,
        );
      }
      return reminder;
    }).toList();

    _persist(_state.copyWith(
      vehicles: nextVehicles,
      reminders: nextReminders,
      records: nextRecords,
    ));
  }

  void deleteRecord(String recordId) {
    _persist(_state.copyWith(
      records: _state.records
          .where((ServiceRecord r) => r.id != recordId)
          .toList(),
    ));
  }

  void saveReminder(ServiceReminder reminder) {
    final bool exists = _state.reminders
        .any((ServiceReminder r) => r.id == reminder.id);
    final List<ServiceReminder> next = exists
        ? _state.reminders
            .map((ServiceReminder r) => r.id == reminder.id ? reminder : r)
            .toList()
        : <ServiceReminder>[..._state.reminders, reminder];
    _persist(_state.copyWith(reminders: next));
  }

  void toggleReminder(String reminderId) {
    final List<ServiceReminder> next = _state.reminders
        .map((ServiceReminder r) =>
            r.id == reminderId ? r.copyWith(isActive: !r.isActive) : r)
        .toList();
    _persist(_state.copyWith(reminders: next));
  }

  void updateSettings(AppSettings settings) =>
      _persist(_state.copyWith(settings: settings));

  void toggleFavoriteMechanic(String mechanicId) {
    final List<String> favorites = <String>[..._state.settings.favoriteMechanicIds];
    if (favorites.contains(mechanicId)) {
      favorites.remove(mechanicId);
    } else {
      favorites.add(mechanicId);
    }
    _persist(_state.copyWith(
      settings: _state.settings.copyWith(favoriteMechanicIds: favorites),
    ));
  }

  void toggleGuideStep(String guideId, int stepIndex, int totalSteps) {
    final Map<String, List<int>> steps =
        Map<String, List<int>>.from(_state.settings.completedGuideSteps);
    final List<int> done = <int>[...(steps[guideId] ?? <int>[])];
    if (done.contains(stepIndex)) {
      done.remove(stepIndex);
    } else {
      done.add(stepIndex);
    }
    if (done.isEmpty) {
      steps.remove(guideId);
    } else {
      steps[guideId] = done
          .where((int i) => i >= 0 && i < totalSteps)
          .toList()
        ..sort();
    }
    _persist(_state.copyWith(
      settings: _state.settings.copyWith(completedGuideSteps: steps),
    ));
  }

  Future<void> resetSampleData() async {
    final GarageState fresh = await _repository.reset();
    _state = fresh;
    notifyListeners();
  }

  List<ServiceReminder> _defaultRemindersFor(Vehicle vehicle) {
    final double leadKm = _state.settings.defaultLeadKm;
    final int leadDays = _state.settings.defaultLeadDays;
    final DateTime now = DateTime.now();
    final double odo = vehicle.odometerKm;
    final bool scooter = vehicle.type == VehicleType.scooter;
    return <ServiceReminder>[
      ServiceReminder(
        id: 'rem-${vehicle.id}-chain',
        vehicleId: vehicle.id,
        category: ServiceCategory.chainLube,
        title: scooter ? 'Drive belt & CVT check' : 'Clean & lube chain',
        intervalKm: scooter ? 600 : 500,
        intervalDays: scooter ? 30 : 20,
        lastServiceKm: odo,
        lastServiceDate: now,
        leadKm: leadKm,
        leadDays: leadDays,
      ),
      ServiceReminder(
        id: 'rem-${vehicle.id}-oil',
        vehicleId: vehicle.id,
        category: ServiceCategory.oilChange,
        title: 'Engine oil & filter',
        intervalKm: scooter ? 2000 : 3000,
        intervalDays: 90,
        lastServiceKm: odo,
        lastServiceDate: now,
        leadKm: leadKm * 1.5,
        leadDays: leadDays + 3,
      ),
      ServiceReminder(
        id: 'rem-${vehicle.id}-brakes',
        vehicleId: vehicle.id,
        category: ServiceCategory.brakeCheck,
        title: scooter ? 'Brake shoe & cable check' : 'Brake pads & fluid check',
        intervalKm: scooter ? 3000 : 4000,
        intervalDays: 180,
        lastServiceKm: odo,
        lastServiceDate: now,
        leadKm: leadKm * 2,
        leadDays: leadDays + 7,
      ),
      ServiceReminder(
        id: 'rem-${vehicle.id}-tyres',
        vehicleId: vehicle.id,
        category: ServiceCategory.tyreHealth,
        title: 'Tyre pressure & tread',
        intervalKm: scooter ? 8000 : 10000,
        intervalDays: 365,
        lastServiceKm: odo,
        lastServiceDate: now,
        leadKm: leadKm * 3,
        leadDays: leadDays + 23,
      ),
    ];
  }
}
