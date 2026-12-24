import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/reminder_calculator.dart';
import '../../core/widgets/garage_scope.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/service_reminder.dart';
import '../../data/models/vehicle.dart';
import '../../state/garage_controller.dart';
import '../services/widgets/odometer_dialog.dart';
import 'widgets/health_category_card.dart';
import 'widgets/upcoming_alert_banner.dart';
import 'widgets/vehicle_header_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onNavigate});

  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final GarageController controller = GarageScope.of(context);
    final Vehicle? vehicle = controller.activeVehicle;
    final AppSettings settings = controller.settings;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BikeBuddyGarage'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Update odometer',
            onPressed: vehicle == null
                ? null
                : () => OdometerDialog.show(
                    context,
                    vehicle: vehicle,
                    unit: settings.unitLabel,
                    onSave: (double km) =>
                        controller.updateOdometer(km),
                  ),
            icon: const Icon(Icons.speed),
          ),
        ],
      ),
      body: vehicle == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: controller.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: <Widget>[
                  VehicleHeaderCard(
                    vehicle: vehicle,
                    vehicles: controller.vehicles,
                    unit: settings.distanceUnit,
                    onSelect: controller.setActiveVehicle,
                    onUpdateOdometer: () => OdometerDialog.show(
                      context,
                      vehicle: vehicle,
                      unit: settings.unitLabel,
                      onSave: (double km) =>
                          controller.updateOdometer(km),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _HealthOverview(
                    vehicle: vehicle,
                    controller: controller,
                    unit: settings.unitLabel,
                    currency: settings.currencySymbol,
                    onNavigate: onNavigate,
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: 'Quick actions',
                    subtitle: 'Stay ahead of wear and repair costs',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.play_arrow_rounded,
                          label: 'DIY guides',
                          color: theme.colorScheme.primary,
                          onTap: () => onNavigate?.call(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.storefront_outlined,
                          label: 'Mechanics',
                          color: theme.colorScheme.tertiary,
                          onTap: () => onNavigate?.call(3),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.receipt_long_outlined,
                          label: 'History',
                          color: theme.colorScheme.secondary,
                          onTap: () => onNavigate?.call(1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(Icons.info_outline,
                                  size: 18,
                                  color: theme.colorScheme.primary),
                              const SizedBox(width: 8),
                              Text(
                                'Sample garage data',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Vehicles, logs and price estimates are illustrative samples. '
                            'Update your odometer, log real services, and manage everything offline in Settings.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _HealthOverview extends StatelessWidget {
  const _HealthOverview({
    required this.vehicle,
    required this.controller,
    required this.unit,
    required this.currency,
    required this.onNavigate,
  });

  final Vehicle vehicle;
  final GarageController controller;
  final String unit;
  final String currency;
  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final List<ServiceReminder> reminders =
        controller.remindersFor(vehicle.id);
    if (reminders.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<({ServiceReminder reminder, ReminderEvaluation eval})> evaluated =
        reminders
            .map((ServiceReminder r) => (
                  reminder: r,
                  eval: ReminderCalculator.evaluate(r, vehicle),
                ))
            .toList();
    final List<({ServiceReminder reminder, ReminderEvaluation eval})> sorted =
        ReminderCalculator.sortByUrgency(
      evaluated,
      evaluator: (({ServiceReminder reminder, ReminderEvaluation eval}) item) =>
          item.eval,
    );
    final int urgentCount = sorted
        .where((({ServiceReminder reminder, ReminderEvaluation eval}) item) =>
            item.eval.status != ReminderStatus.good &&
            controller.settings.remindersEnabled)
        .length;
    final ({ServiceReminder reminder, ReminderEvaluation eval}) top =
        sorted.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (urgentCount > 0)
          UpcomingAlertBanner(
            evaluation: top.eval,
            title: top.reminder.title,
            urgentCount: urgentCount,
            onTap: () => onNavigate?.call(1),
          ),
        if (urgentCount > 0) const SizedBox(height: 16),
        SectionHeader(
          title: 'Maintenance health',
          subtitle: '${vehicle.name} · ${Formatters.distance(vehicle.odometerKm, unit: unit)} · '
              '${Formatters.money(controller.totalSpendFor(vehicle.id), symbol: currency)} logged',
          action: TextButton(
            onPressed: () => onNavigate?.call(1),
            child: const Text('Manage'),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.88,
          ),
          itemCount: sorted.length,
          itemBuilder: (BuildContext context, int index) {
            final ({ServiceReminder reminder, ReminderEvaluation eval}) item =
                sorted[index];
            return HealthCategoryCard(
              reminder: item.reminder,
              evaluation: item.eval,
              onTap: () => onNavigate?.call(1),
            );
          },
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: <Widget>[
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
