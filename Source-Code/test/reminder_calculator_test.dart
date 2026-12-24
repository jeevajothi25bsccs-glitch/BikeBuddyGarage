import 'package:bike_buddy_garage/core/utils/reminder_calculator.dart';
import 'package:bike_buddy_garage/data/models/service_reminder.dart';
import 'package:bike_buddy_garage/data/models/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 23);
  final Vehicle bike = Vehicle(
    id: 'v1',
    name: 'Test Bike',
    type: VehicleType.motorcycle,
    makeModel: 'Test 150',
    year: 2022,
    engineCc: 150,
    plateNumber: 'TN 01 AA 1000',
    odometerKm: 10000,
    avgDailyKm: 25,
    frontTyrePsi: 30,
    rearTyrePsi: 32,
    updatedAt: now,
  );

  ServiceReminder reminder({
    String id = 'r1',
    double? intervalKm = 500,
    int? intervalDays = 20,
    double lastServiceKm = 9700,
    DateTime? lastServiceDate,
    double leadKm = 200,
    int leadDays = 7,
  }) {
    return ServiceReminder(
      id: id,
      vehicleId: 'v1',
      category: ServiceCategory.chainLube,
      title: 'Chain lube',
      intervalKm: intervalKm,
      intervalDays: intervalDays,
      lastServiceKm: lastServiceKm,
      lastServiceDate: lastServiceDate ?? DateTime(2026, 12, 11),
      leadKm: leadKm,
      leadDays: leadDays,
    );
  }

  test('km and time both healthy when far from due', () {
    final ReminderEvaluation e =
        ReminderCalculator.evaluate(reminder(), bike, now: now);
    expect(e.status, ReminderStatus.good);
    expect(e.remainingKm, 200);
    expect(e.remainingDays, 8);
    expect(e.projectedDaysByKm, 8);
    expect(e.healthPercent, 40);
  });

  test('km trigger marks due soon within lead distance', () {
    final ReminderEvaluation e = ReminderCalculator.evaluate(
      reminder(lastServiceKm: 9550),
      bike,
      now: now,
    );
    expect(e.status, ReminderStatus.dueSoon);
    expect(e.remainingKm, 50);
    expect(e.statusKey, 'dueSoon');
  });

  test('overdue when either km or days trigger passes', () {
    final ReminderEvaluation byKm = ReminderCalculator.evaluate(
      reminder(lastServiceKm: 9300),
      bike,
      now: now,
    );
    final ReminderEvaluation byDays = ReminderCalculator.evaluate(
      reminder(lastServiceDate: DateTime(2026, 12, 1)),
      bike,
      now: now,
    );
    expect(byKm.status, ReminderStatus.overdue);
    expect(byDays.status, ReminderStatus.overdue);
    expect(byDays.healthPercent, 0);
  });

  test('supports km-only and days-only reminders', () {
    final ReminderEvaluation kmOnly = ReminderCalculator.evaluate(
      reminder(intervalDays: null),
      bike,
      now: now,
    );
    final ReminderEvaluation daysOnly = ReminderCalculator.evaluate(
      reminder(intervalKm: null),
      bike,
      now: now,
    );
    expect(kmOnly.remainingDays, isNull);
    expect(daysOnly.remainingKm, isNull);
    expect(daysOnly.remainingDays, 8);
  });

  test('sorts the most urgent reminder first', () {
    final List<ServiceReminder> items = <ServiceReminder>[
      reminder(id: 'good', lastServiceKm: 9800),
      reminder(id: 'overdue', lastServiceKm: 9400),
      reminder(id: 'soon', lastServiceKm: 9600),
    ];
    final List<String> ordered = ReminderCalculator.sortByUrgency(
      items,
      evaluator: (ServiceReminder r) =>
          ReminderCalculator.evaluate(r, bike, now: now),
    ).map((ServiceReminder r) => r.id).toList();
    expect(ordered, <String>['overdue', 'soon', 'good']);
  });
}
