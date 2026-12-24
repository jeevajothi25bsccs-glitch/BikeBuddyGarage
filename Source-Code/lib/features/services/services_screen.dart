import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/reminder_calculator.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/garage_scope.dart';
import '../../core/widgets/metric_tile.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/service_record.dart';
import '../../data/models/service_reminder.dart';
import '../../data/models/vehicle.dart';
import '../../state/garage_controller.dart';
import 'widgets/log_service_sheet.dart';
import 'widgets/odometer_dialog.dart';
import 'widgets/reminder_editor_sheet.dart';

enum _ServiceFilter { all, overdue, dueSoon, history }

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  _ServiceFilter _filter = _ServiceFilter.all;

  @override
  Widget build(BuildContext context) {
    final GarageController controller = GarageScope.of(context);
    final Vehicle? vehicle = controller.activeVehicle;
    final AppSettings settings = controller.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services & reminders'),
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
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => LogServiceSheet.show(context, vehicle: vehicle),
              icon: const Icon(Icons.add_task),
              label: const Text('Log service'),
            ),
      body: vehicle == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(
              vehicle: vehicle,
              settings: settings,
              controller: controller,
              filter: _filter,
              onFilterChanged: (_ServiceFilter filter) =>
                  setState(() => _filter = filter),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.vehicle,
    required this.settings,
    required this.controller,
    required this.filter,
    required this.onFilterChanged,
  });

  final Vehicle vehicle;
  final AppSettings settings;
  final GarageController controller;
  final _ServiceFilter filter;
  final ValueChanged<_ServiceFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<ServiceReminder> reminders =
        controller.remindersFor(vehicle.id);
    final List<({ServiceReminder reminder, ReminderEvaluation eval})> evaluated =
        reminders
            .map((ServiceReminder r) => (
                  reminder: r,
                  eval: ReminderCalculator.evaluate(r, vehicle),
                ))
            .toList();
    final int overdue = evaluated
        .where((({ServiceReminder reminder, ReminderEvaluation eval}) e) =>
            e.eval.status == ReminderStatus.overdue &&
            settings.remindersEnabled)
        .length;
    final int dueSoon = evaluated
        .where((({ServiceReminder reminder, ReminderEvaluation eval}) e) =>
            e.eval.status == ReminderStatus.dueSoon &&
            settings.remindersEnabled)
        .length;
    final double spend = controller.totalSpendFor(vehicle.id);

    final List<({ServiceReminder reminder, ReminderEvaluation eval})> sorted =
        ReminderCalculator.sortByUrgency(
      evaluated,
      evaluator: (({ServiceReminder reminder, ReminderEvaluation eval}) e) =>
          e.eval,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: MetricTile(
                label: 'Overdue',
                value: '$overdue',
                icon: Icons.warning_amber_rounded,
                color: overdue > 0
                    ? Formatters.statusColor('overdue',
                        isDark: theme.brightness == Brightness.dark)
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricTile(
                label: 'Due soon',
                value: '$dueSoon',
                icon: Icons.schedule,
                color: dueSoon > 0
                    ? Formatters.statusColor('dueSoon',
                        isDark: theme.brightness == Brightness.dark)
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricTile(
                label: 'Logged spend',
                value: Formatters.money(spend, symbol: settings.currencySymbol),
                icon: Icons.currency_rupee,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final ({_ServiceFilter value, String label}) chip in <
                  ({_ServiceFilter value, String label})>[
                (value: _ServiceFilter.all, label: 'All reminders'),
                (value: _ServiceFilter.overdue, label: 'Overdue'),
                (value: _ServiceFilter.dueSoon, label: 'Due soon'),
                (value: _ServiceFilter.history, label: 'History'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(chip.label),
                    selected: filter == chip.value,
                    onSelected: (_) => onFilterChanged(chip.value),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (filter == _ServiceFilter.history)
          _HistoryList(
            vehicle: vehicle,
            settings: settings,
            controller: controller,
          )
        else
          _ReminderList(
            items: sorted.where((({ServiceReminder reminder, ReminderEvaluation eval}) e) {
              switch (filter) {
                case _ServiceFilter.overdue:
                  return settings.remindersEnabled &&
                      e.eval.status == ReminderStatus.overdue;
                case _ServiceFilter.dueSoon:
                  return settings.remindersEnabled &&
                      e.eval.status == ReminderStatus.dueSoon;
                case _ServiceFilter.all:
                case _ServiceFilter.history:
                  return true;
              }
            }).toList(),
            vehicle: vehicle,
            settings: settings,
            controller: controller,
          ),
      ],
    );
  }
}

class _ReminderList extends StatelessWidget {
  const _ReminderList({
    required this.items,
    required this.vehicle,
    required this.settings,
    required this.controller,
  });

  final List<({ServiceReminder reminder, ReminderEvaluation eval})> items;
  final Vehicle vehicle;
  final AppSettings settings;
  final GarageController controller;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.verified_user_outlined,
        title: 'Nothing due here',
        message: 'No reminders match this filter. Great job keeping up with maintenance!',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Reminders',
          subtitle: '${vehicle.name} · dual km + time triggers',
        ),
        const SizedBox(height: 10),
        ...items.map(
          (({ServiceReminder reminder, ReminderEvaluation eval}) item) {
            final ServiceReminder reminder = item.reminder;
            final ReminderEvaluation eval = item.eval;
            final String status = settings.remindersEnabled
                ? eval.statusKey
                : 'good';
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(reminder.category.icon,
                            color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                reminder.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                reminder.category.label,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          status: status,
                          label: settings.remindersEnabled
                              ? eval.statusLabel
                              : 'Paused',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      settings.remindersEnabled
                          ? eval.primaryMessage
                          : 'Reminders paused in Settings',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      eval.detailMessage,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: eval.healthPercent / 100,
                      minHeight: 5,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          '${eval.healthPercent}% interval left · ${eval.nextDueLabel}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        Switch(
                          value: reminder.isActive,
                          onChanged: (_) =>
                              controller.toggleReminder(reminder.id),
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => LogServiceSheet.show(
                              context,
                              vehicle: vehicle,
                              initialCategory: reminder.category,
                              initialTitle: reminder.title,
                            ),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Log service'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          onPressed: () => ReminderEditorSheet.show(
                            context,
                            reminder: reminder,
                          ),
                          tooltip: 'Edit interval',
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({
    required this.vehicle,
    required this.settings,
    required this.controller,
  });

  final Vehicle vehicle;
  final AppSettings settings;
  final GarageController controller;

  @override
  Widget build(BuildContext context) {
    final List<ServiceRecord> records = controller.recordsFor(vehicle.id);
    if (records.isEmpty) {
      return const EmptyState(
        icon: Icons.history,
        title: 'No service history yet',
        message: 'Tap "Log service" to record your first maintenance entry.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Service history',
          subtitle: '${records.length} entries · ${vehicle.name}',
        ),
        const SizedBox(height: 10),
        ...records.map((ServiceRecord record) {
          final List<String> details = <String>[
            Formatters.distance(record.odometerKm, unit: settings.unitLabel),
            if (record.mechanicName != null) record.mechanicName!,
            if (record.brakePadPct != null) 'Pads ${record.brakePadPct}%',
            if (record.tyreTreadMm != null) 'Tread ${record.tyreTreadMm} mm',
            if (record.tyrePsi != null) '${record.tyrePsi} PSI',
          ];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(record.category.icon, size: 20),
              ),
              title: Text(record.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('${Formatters.date(record.performedAt)} · ${details.join(' · ')}'),
                  if (record.notes != null)
                    Text(
                      record.notes!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    Formatters.money(record.cost,
                        symbol: settings.currencySymbol),
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    tooltip: 'Delete record',
                    onPressed: () => controller.deleteRecord(record.id),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
