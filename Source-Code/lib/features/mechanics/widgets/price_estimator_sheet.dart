import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/garage_scope.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/mechanic.dart';
import '../../../data/models/service_reminder.dart';
import '../../../data/models/vehicle.dart';
import '../../../state/garage_controller.dart';

class PriceEstimatorSheet extends StatefulWidget {
  const PriceEstimatorSheet({super.key, this.initialMechanicId});

  final String? initialMechanicId;

  static Future<void> show(
    BuildContext context, {
    String? initialMechanicId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => PriceEstimatorSheet(
        initialMechanicId: initialMechanicId,
      ),
    );
  }

  @override
  State<PriceEstimatorSheet> createState() => _PriceEstimatorSheetState();
}

class _PriceEstimatorSheetState extends State<PriceEstimatorSheet> {
  late String? _mechanicId = widget.initialMechanicId;
  late VehicleType _vehicleType =
      GarageScope.of(context).activeVehicle?.type ?? VehicleType.motorcycle;
  ServiceCategory _category = ServiceCategory.oilChange;

  static ({double min, double max})? estimateRange(
    List<Mechanic> mechanics,
    String? mechanicId,
    ServiceCategory category,
    VehicleType type,
  ) {
    final List<Mechanic> pool = mechanicId == null
        ? mechanics
        : mechanics.where((Mechanic m) => m.id == mechanicId).toList();
    final List<({double min, double max})> ranges = <({double min, double max})>[];
    for (final Mechanic mechanic in pool) {
      for (final PriceEstimateItem item in mechanic.priceEstimates) {
        if (item.category == category) {
          ranges.add(item.rangeFor(type));
        }
      }
    }
    if (ranges.isEmpty) return null;
    final double min = ranges.map((({double min, double max}) r) => r.min)
        .reduce(math.min);
    final double max = ranges.map((({double min, double max}) r) => r.max)
        .reduce(math.max);
    return (min: min, max: max);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final GarageController controller = GarageScope.of(context);
    final AppSettings settings = controller.settings;
    final List<Mechanic> mechanics = controller.mechanics;
    final ({double min, double max})? range =
        estimateRange(mechanics, _mechanicId, _category, _vehicleType);
    final double? midpoint =
        range == null ? null : (range.min + range.max) / 2;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Fair price estimator',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Compare sample market ranges before approving a repair.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Vehicle type'),
            const SizedBox(height: 8),
            SegmentedButton<VehicleType>(
              segments: const <ButtonSegment<VehicleType>>[
                ButtonSegment<VehicleType>(
                  value: VehicleType.motorcycle,
                  label: Text('Motorcycle'),
                  icon: Icon(Icons.two_wheeler),
                ),
                ButtonSegment<VehicleType>(
                  value: VehicleType.scooter,
                  label: Text('Scooter'),
                  icon: Icon(Icons.electric_scooter),
                ),
              ],
              selected: <VehicleType>{_vehicleType},
              onSelectionChanged: (Set<VehicleType> selected) =>
                  setState(() => _vehicleType = selected.first),
            ),
            const SizedBox(height: 14),
            const Text('Job'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final ServiceCategory category in ServiceCategory.values)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const Text('Mechanic'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              initialValue: _mechanicId,
              decoration: const InputDecoration(
                labelText: 'Compare scope',
              ),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All trusted mechanics'),
                ),
                ...mechanics.map((Mechanic m) => DropdownMenuItem<String?>(
                      value: m.id,
                      child: Text(m.name),
                    )),
              ],
              onChanged: (String? value) =>
                  setState(() => _mechanicId = value),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: <Widget>[
                  Text(
                    'FAIR ESTIMATE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    range == null
                        ? 'No estimate available'
                        : Formatters.priceRange(
                            range.min,
                            range.max,
                            symbol: settings.currencySymbol,
                          ),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  if (midpoint != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      'Typical midpoint ${Formatters.money(midpoint, symbol: settings.currencySymbol)} · '
                      '${_vehicleType.label}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer
                            .withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Prices are curated sample ranges for ${_category.label.toLowerCase()}. '
              'Parts and taxes may vary by model and location.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
