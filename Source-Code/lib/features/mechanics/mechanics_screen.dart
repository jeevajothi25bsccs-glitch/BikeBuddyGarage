import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/garage_scope.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/mechanic.dart';
import '../../data/models/service_reminder.dart';
import '../../state/garage_controller.dart';
import 'widgets/mechanic_detail_sheet.dart';
import 'widgets/price_estimator_sheet.dart';

enum _MechanicFilter { all, verified, favorites }

class MechanicsScreen extends StatefulWidget {
  const MechanicsScreen({super.key});

  @override
  State<MechanicsScreen> createState() => _MechanicsScreenState();
}

class _MechanicsScreenState extends State<MechanicsScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  _MechanicFilter _filter = _MechanicFilter.all;
  ServiceCategory? _specialty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GarageController controller = GarageScope.of(context);
    final AppSettings settings = controller.settings;
    final List<Mechanic> mechanics = controller.mechanics.where((Mechanic m) {
      final bool text = _query.isEmpty ||
          m.name.toLowerCase().contains(_query) ||
          m.area.toLowerCase().contains(_query);
      final bool verified =
          _filter != _MechanicFilter.verified || m.verified;
      final bool favorite = _filter != _MechanicFilter.favorites ||
          settings.favoriteMechanicIds.contains(m.id);
      final bool specialty = _specialty == null ||
          m.specialties.contains(_specialty);
      return text && verified && favorite && specialty;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Trusted mechanics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          TextField(
            controller: _search,
            onChanged: (String value) =>
                setState(() => _query = value.toLowerCase().trim()),
            decoration: const InputDecoration(
              hintText: 'Search mechanic or area',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == _MechanicFilter.all,
                  onSelected: (_) =>
                      setState(() => _filter = _MechanicFilter.all),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Verified'),
                  avatar: const Icon(Icons.verified, size: 15),
                  selected: _filter == _MechanicFilter.verified,
                  onSelected: (_) =>
                      setState(() => _filter = _MechanicFilter.verified),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Favorites'),
                  avatar: const Icon(Icons.favorite_outline, size: 15),
                  selected: _filter == _MechanicFilter.favorites,
                  onSelected: (_) =>
                      setState(() => _filter = _MechanicFilter.favorites),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ChoiceChip(
                  label: const Text('Any specialty'),
                  selected: _specialty == null,
                  onSelected: (_) => setState(() => _specialty = null),
                ),
                const SizedBox(width: 8),
                for (final ServiceCategory category in ServiceCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category.label),
                      selected: _specialty == category,
                      onSelected: (_) =>
                          setState(() => _specialty = category),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(Icons.calculate_outlined),
              title: const Text('Fair price estimator'),
              subtitle: const Text(
                  'Compare sample rates for scooters and motorcycles'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => PriceEstimatorSheet.show(context),
            ),
          ),
          const SizedBox(height: 14),
          if (mechanics.isEmpty)
            const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'No mechanics match',
              message: 'Try clearing the search or specialty filters.',
            )
          else
            ...mechanics.map((Mechanic mechanic) {
              final bool favorite =
                  settings.favoriteMechanicIds.contains(mechanic.id);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () =>
                      MechanicDetailSheet.show(context, mechanic: mechanic),
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      mechanic.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  if (mechanic.verified)
                                    Icon(
                                      Icons.verified,
                                      size: 18,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => controller
                                  .toggleFavoriteMechanic(mechanic.id),
                              tooltip: favorite
                                  ? 'Remove favorite'
                                  : 'Add favorite',
                              icon: Icon(
                                favorite
                                    ? Icons.favorite
                                    : Icons.favorite_outline,
                                color: favorite
                                    ? Theme.of(context).colorScheme.error
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            const Icon(Icons.star,
                                size: 15, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '${mechanic.rating} (${mechanic.reviewCount})',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 10),
                            Icon(Icons.location_on_outlined,
                                size: 15,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                mechanic.area,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: mechanic.specialties
                              .take(3)
                              .map((ServiceCategory c) => Chip(
                                    label: Text(c.label),
                                    visualDensity: VisualDensity.compact,
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              mechanic.hours,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              'View prices',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
