import 'dart:convert';

import 'package:bike_buddy_garage/data/models/app_settings.dart';
import 'package:bike_buddy_garage/data/models/mechanic.dart';
import 'package:bike_buddy_garage/data/models/service_record.dart';
import 'package:bike_buddy_garage/data/models/service_reminder.dart';
import 'package:bike_buddy_garage/data/models/vehicle.dart';
import 'package:bike_buddy_garage/data/repositories/garage_repository.dart';
import 'package:bike_buddy_garage/data/repositories/local_storage_service.dart';
import 'package:bike_buddy_garage/data/seed/seed_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vehicle, reminder and record survive JSON round-trip', () {
    final DateTime now = DateTime(2026, 12, 23, 10, 30);
    final Vehicle vehicle = Vehicle(
      id: 'v1',
      name: 'Commuter',
      type: VehicleType.scooter,
      makeModel: 'Activa 125',
      year: 2024,
      engineCc: 125,
      plateNumber: 'TN 09 ZZ 9999',
      odometerKm: 3456.5,
      avgDailyKm: 18.5,
      frontTyrePsi: 28,
      rearTyrePsi: 30,
      updatedAt: now,
    );
    final ServiceReminder reminder = ServiceReminder(
      id: 'r1',
      vehicleId: 'v1',
      category: ServiceCategory.oilChange,
      title: 'Oil change',
      intervalKm: 2000,
      intervalDays: 90,
      lastServiceKm: 3000,
      lastServiceDate: now,
      leadKm: 250,
      leadDays: 10,
    );
    final ServiceRecord record = ServiceRecord(
      id: 'rec1',
      vehicleId: 'v1',
      category: ServiceCategory.oilChange,
      title: 'Oil + filter',
      performedAt: now,
      odometerKm: 3000,
      cost: 850.5,
      mechanicName: 'Suresh Auto Works',
      brakePadPct: 75,
      tyreTreadMm: 4.2,
      tyrePsi: 30,
    );

    expect(Vehicle.fromJson(jsonDecode(jsonEncode(vehicle.toJson()))).name,
        'Commuter');
    expect(Vehicle.fromJson(jsonDecode(jsonEncode(vehicle.toJson()))).type,
        VehicleType.scooter);
    final ServiceReminder decodedReminder =
        ServiceReminder.fromJson(jsonDecode(jsonEncode(reminder.toJson())));
    expect(decodedReminder.intervalKm, 2000);
    expect(decodedReminder.category, ServiceCategory.oilChange);
    final ServiceRecord decodedRecord =
        ServiceRecord.fromJson(jsonDecode(jsonEncode(record.toJson())));
    expect(decodedRecord.cost, 850.5);
    expect(decodedRecord.tyreTreadMm, 4.2);
  });

  test('AppSettings preserves theme, units, favorites and guide steps', () {
    const AppSettings settings = AppSettings(
      themeMode: AppThemeMode.dark,
      activeVehicleId: 'v2',
      distanceUnit: DistanceUnit.mi,
      currencySymbol: '₹',
      remindersEnabled: false,
      defaultLeadKm: 150,
      defaultLeadDays: 5,
      favoriteMechanicIds: <String>['mech-suresh'],
      completedGuideSteps: <String, List<int>>{'guide-chain': <int>[0, 1]},
    );
    final AppSettings decoded =
        AppSettings.fromJson(jsonDecode(jsonEncode(settings.toJson())));
    expect(decoded.themeMode, AppThemeMode.dark);
    expect(decoded.flutterThemeMode, ThemeMode.dark);
    expect(decoded.distanceUnit, DistanceUnit.mi);
    expect(decoded.favoriteMechanicIds, <String>['mech-suresh']);
    expect(decoded.completedGuideSteps['guide-chain'], <int>[0, 1]);
  });

  test('repository seeds then reloads persisted state', () async {
    final InMemoryStore store = InMemoryStore();
    final DateTime now = DateTime(2026, 12, 23);
    final GarageRepository repository =
        GarageRepository(store, now: now);

    final GarageState seeded = await repository.load();
    expect(seeded.vehicles.length, 2);
    expect(seeded.reminders.length, 8);
    expect(await store.read(GarageRepository.storageKey), isNotNull);

    final GarageState modified = seeded.copyWith(
      vehicles: <Vehicle>[
        ...seeded.vehicles,
        Vehicle(
          id: 'v3',
          name: 'Extra',
          type: VehicleType.scooter,
          makeModel: 'Test',
          year: 2025,
          engineCc: 110,
          plateNumber: 'X',
          odometerKm: 100,
          avgDailyKm: 10,
          frontTyrePsi: 28,
          rearTyrePsi: 30,
          updatedAt: now,
        ),
      ],
    );
    await repository.save(modified);
    final GarageState reloaded = await repository.load();
    expect(reloaded.vehicles.length, 3);
  });

  test('seed data has guides and mechanics with price estimates', () {
    expect(SeedData.guides.length, greaterThanOrEqualTo(4));
    expect(SeedData.mechanics.length, greaterThanOrEqualTo(4));
    for (final Mechanic mechanic in SeedData.mechanics) {
      expect(mechanic.priceEstimates, isNotEmpty);
    }
  });
}
