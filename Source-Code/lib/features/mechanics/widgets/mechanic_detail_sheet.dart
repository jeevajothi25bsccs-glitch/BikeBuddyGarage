import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/garage_scope.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/mechanic.dart';
import '../../../data/models/service_reminder.dart';
import '../../../data/models/vehicle.dart';
import '../../../state/garage_controller.dart';
import 'price_estimator_sheet.dart';

class MechanicDetailSheet extends StatelessWidget {
  const MechanicDetailSheet({super.key, required this.mechanic});

  final Mechanic mechanic;

  static Future<void> show(
    BuildContext context, {
    required Mechanic mechanic,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) =>
          MechanicDetailSheet(mechanic: mechanic),
    );
  }

  Future<void> _call(BuildContext context) async {
    final Uri uri = Uri.parse('tel:${mechanic.phone.replaceAll(' ', '')}');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dial ${mechanic.phone} to call')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final GarageController controller = GarageScope.of(context);
    final AppSettings settings = controller.settings;
    final VehicleType type =
        controller.activeVehicle?.type ?? VehicleType.motorcycle;
    final bool favorite =
        settings.favoriteMechanicIds.contains(mechanic.id);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 26,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.storefront,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              mechanic.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (mechanic.verified)
                            const Icon(Icons.verified,
                                color: Colors.teal, size: 20),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        mechanic.area,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      controller.toggleFavoriteMechanic(mechanic.id),
                  tooltip: favorite ? 'Remove favorite' : 'Add favorite',
                  icon: Icon(
                    favorite ? Icons.favorite : Icons.favorite_outline,
                    color: favorite ? theme.colorScheme.error : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                const Icon(Icons.star, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${mechanic.rating} (${mechanic.reviewCount} reviews)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.access_time,
                    size: 16, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    mechanic.hours,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: mechanic.specialties
                  .map<Widget>((ServiceCategory c) => Chip(
                        label: Text(c.label),
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _call(context),
              icon: const Icon(Icons.call),
              label: Text(mechanic.phone),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Fair price estimates',
              subtitle: 'Showing ${type.label} ranges · sample data',
            ),
            const SizedBox(height: 8),
            ...mechanic.priceEstimates.map((PriceEstimateItem item) {
              final ({double min, double max}) range = item.rangeFor(type);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(item.jobName),
                  subtitle: Text(
                    item.includesParts
                        ? 'Includes parts & labour'
                        : 'Labour / inspection (parts extra)',
                  ),
                  trailing: Text(
                    Formatters.priceRange(
                      range.min,
                      range.max,
                      symbol: settings.currencySymbol,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => PriceEstimatorSheet.show(
                context,
                initialMechanicId: mechanic.id,
              ),
              icon: const Icon(Icons.calculate_outlined),
              label: const Text('Open fair price estimator'),
            ),
          ],
        ),
      ),
    );
  }
}
