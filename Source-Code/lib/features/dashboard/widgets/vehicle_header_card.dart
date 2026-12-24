import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/vehicle.dart';

class VehicleHeaderCard extends StatelessWidget {
  const VehicleHeaderCard({
    super.key,
    required this.vehicle,
    required this.vehicles,
    required this.unit,
    required this.onSelect,
    required this.onUpdateOdometer,
  });

  final Vehicle vehicle;
  final List<Vehicle> vehicles;
  final DistanceUnit unit;
  final ValueChanged<String> onSelect;
  final VoidCallback onUpdateOdometer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String unitLabel = unit == DistanceUnit.mi ? 'mi' : 'km';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    vehicle.type.icon,
                    color: theme.colorScheme.onPrimaryContainer,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        vehicle.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${vehicle.subtitle} · ${vehicle.plateNumber}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: onUpdateOdometer,
                  tooltip: 'Update odometer',
                  icon: const Icon(Icons.speed),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'ODOMETER',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.distance(vehicle.odometerKm,
                              unit: unitLabel),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        'AVG / DAY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Formatters.distance(vehicle.avgDailyKm,
                            unit: unitLabel),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (vehicles.length > 1) ...<Widget>[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: vehicles.map((Vehicle v) {
                  final bool selected = v.id == vehicle.id;
                  return ChoiceChip(
                    label: Text(v.name),
                    avatar: Icon(v.type.icon, size: 15),
                    selected: selected,
                    onSelected: (_) => onSelect(v.id),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
