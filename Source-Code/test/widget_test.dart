import 'package:bike_buddy_garage/app.dart';
import 'package:bike_buddy_garage/data/models/app_settings.dart';
import 'package:bike_buddy_garage/data/models/service_record.dart';
import 'package:bike_buddy_garage/data/models/service_reminder.dart';
import 'package:bike_buddy_garage/data/repositories/garage_repository.dart';
import 'package:bike_buddy_garage/data/repositories/local_storage_service.dart';
import 'package:bike_buddy_garage/state/garage_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<GarageController> _readyController(DateTime now) async {
  final GarageController controller =
      GarageController(GarageRepository(InMemoryStore(), now: now));
  await controller.load();
  return controller;
}

void main() {
  final DateTime now = DateTime(2026, 12, 23);

  testWidgets('dashboard loads sample garage and shows reminders',
      (WidgetTester tester) async {
    final GarageController controller = await _readyController(now);
    await tester.pumpWidget(BikeBuddyGarageApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('BikeBuddyGarage'), findsOneWidget);
    expect(find.text('Thunder 150'), findsWidgets);
    expect(find.text('Maintenance health'), findsOneWidget);
    expect(find.text('Chain lubrication'), findsOneWidget);
    expect(find.text('Brake check'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('odometer update, service log and theme persist in controller',
      (WidgetTester tester) async {
    final GarageController controller = await _readyController(now);
    final String vehicleId = controller.activeVehicle!.id;
    final ServiceReminder chain = controller
        .remindersFor(vehicleId)
        .firstWhere((ServiceReminder r) =>
            r.category == ServiceCategory.chainLube);

    controller.updateOdometer(20000);
    expect(controller.activeVehicle!.odometerKm, 20000);
    expect(chain.lastServiceKm + chain.intervalKm! - 20000, lessThan(0));

    controller.logService(
      ServiceRecord(
        id: 'new-log',
        vehicleId: vehicleId,
        category: ServiceCategory.chainLube,
        title: 'Chain lube',
        performedAt: now,
        odometerKm: 20000,
        cost: 350,
      ),
    );
    final ServiceReminder updated = controller
        .remindersFor(vehicleId)
        .firstWhere((ServiceReminder r) => r.id == chain.id);
    expect(updated.lastServiceKm, 20000);
    expect(updated.lastServiceDate, now);

    controller.updateSettings(
        controller.settings.copyWith(themeMode: AppThemeMode.dark));
    await tester.pumpWidget(BikeBuddyGarageApp(controller: controller));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, AppThemeMode.dark);
    expect(Theme.of(tester.element(find.text('BikeBuddyGarage'))).brightness,
        Brightness.dark);
  });

  testWidgets('favorites and guide checklists are saved',
      (WidgetTester tester) async {
    final GarageController controller = await _readyController(now);
    controller.toggleFavoriteMechanic('mech-ride-right');
    expect(controller.settings.favoriteMechanicIds,
        contains('mech-ride-right'));
    controller.toggleGuideStep('guide-chain', 0, 4);
    expect(controller.settings.completedGuideSteps['guide-chain'], <int>[0]);
    controller.toggleGuideStep('guide-chain', 0, 4);
    expect(controller.settings.completedGuideSteps.containsKey('guide-chain'),
        isFalse);
  });
}
