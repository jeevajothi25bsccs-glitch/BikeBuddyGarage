import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/garage_scope.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/vehicle.dart';
import '../../state/garage_controller.dart';
import 'widgets/vehicle_form_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Reset sample data?'),
        content: const Text(
          'This replaces all vehicles, reminders, logs and preferences with the '
          'original illustrative BikeBuddyGarage sample data.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await GarageScope.of(context).resetSampleData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sample garage restored')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final GarageController controller = GarageScope.of(context);
    final AppSettings settings = controller.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & garage')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => VehicleFormSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Add vehicle'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: <Widget>[
          SectionHeader(
            title: 'Appearance',
            subtitle: 'Material 3 themes',
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Theme mode'),
                  const SizedBox(height: 10),
                  SegmentedButton<AppThemeMode>(
                    segments: const <ButtonSegment<AppThemeMode>>[
                      ButtonSegment<AppThemeMode>(
                        value: AppThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto),
                      ),
                      ButtonSegment<AppThemeMode>(
                        value: AppThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment<AppThemeMode>(
                        value: AppThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode),
                      ),
                    ],
                    selected: <AppThemeMode>{settings.themeMode},
                    onSelectionChanged: (Set<AppThemeMode> selected) =>
                        controller.updateSettings(
                      settings.copyWith(themeMode: selected.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: 'Reminders & units',
            subtitle: 'Applies to every vehicle',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: const Text('Service reminders'),
                  subtitle: const Text(
                      'Show overdue and due-soon alerts in Garage & Services'),
                  value: settings.remindersEnabled,
                  onChanged: (bool value) => controller.updateSettings(
                    settings.copyWith(remindersEnabled: value),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: <Widget>[
                      const Expanded(child: Text('Distance unit')),
                      SegmentedButton<DistanceUnit>(
                        segments: const <ButtonSegment<DistanceUnit>>[
                          ButtonSegment<DistanceUnit>(
                              value: DistanceUnit.km, label: Text('km')),
                          ButtonSegment<DistanceUnit>(
                              value: DistanceUnit.mi, label: Text('mi')),
                        ],
                        selected: <DistanceUnit>{settings.distanceUnit},
                        onSelectionChanged: (Set<DistanceUnit> selected) =>
                            controller.updateSettings(
                          settings.copyWith(distanceUnit: selected.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                _LeadThresholds(settings: settings, controller: controller),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Your vehicles',
            subtitle: '${controller.vehicles.length} in garage · offline storage',
            action: TextButton.icon(
              onPressed: () => VehicleFormSheet.show(context),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ),
          const SizedBox(height: 10),
          ...controller.vehicles.map((Vehicle vehicle) {
            final bool active = controller.activeVehicle?.id == vehicle.id;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: active
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHigh,
                  child: Icon(
                    vehicle.type.icon,
                    color: active ? theme.colorScheme.primary : null,
                  ),
                ),
                title: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        vehicle.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (active)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Active',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                subtitle: Text(
                  '${vehicle.subtitle} · ${vehicle.plateNumber} · '
                  '${Formatters.distance(vehicle.odometerKm, unit: settings.unitLabel)}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (String action) {
                    switch (action) {
                      case 'activate':
                        controller.setActiveVehicle(vehicle.id);
                      case 'edit':
                        VehicleFormSheet.show(context, existing: vehicle);
                      case 'delete':
                        controller.deleteVehicle(vehicle.id);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    if (!active)
                      const PopupMenuItem<String>(
                        value: 'activate',
                        child: Text('Make active'),
                      ),
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Text('Edit vehicle'),
                    ),
                    if (controller.vehicles.length > 1)
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete vehicle'),
                      ),
                  ],
                ),
                onTap: () => controller.setActiveVehicle(vehicle.id),
              ),
            );
          }),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Data',
            subtitle: 'Everything stays on this device',
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context),
            icon: const Icon(Icons.restore),
            label: const Text('Restore sample data'),
          ),
          const SizedBox(height: 20),
          Text(
            'BikeBuddyGarage 1.0.0 · Offline-first two-wheeler care. '
            'Mechanic listings and price estimates are illustrative sample data.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeadThresholds extends StatefulWidget {
  const _LeadThresholds({required this.settings, required this.controller});

  final AppSettings settings;
  final GarageController controller;

  @override
  State<_LeadThresholds> createState() => _LeadThresholdsState();
}

class _LeadThresholdsState extends State<_LeadThresholds> {
  late final TextEditingController _km;
  late final TextEditingController _days;

  @override
  void initState() {
    super.initState();
    _km = TextEditingController(
        text: widget.settings.defaultLeadKm.round().toString());
    _days =
        TextEditingController(text: widget.settings.defaultLeadDays.toString());
  }

  @override
  void dispose() {
    _km.dispose();
    _days.dispose();
    super.dispose();
  }

  void _save() {
    final double km = double.tryParse(_km.text.trim()) ?? 200;
    final int days = int.tryParse(_days.text.trim()) ?? 7;
    widget.controller.updateSettings(
      widget.settings.copyWith(
        defaultLeadKm: km >= 0 ? km : 200,
        defaultLeadDays: days >= 0 ? days : 7,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Default "due soon" warning'),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _km,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'km before'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _days,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'days before'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _save,
              child: const Text('Save defaults'),
            ),
          ),
        ],
      ),
    );
  }
}
