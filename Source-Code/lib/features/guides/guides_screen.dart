import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/garage_scope.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/how_to_guide.dart';
import '../../data/models/service_reminder.dart';
import '../../data/models/vehicle.dart';
import '../../state/garage_controller.dart';
import 'guide_detail_screen.dart';

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  ServiceCategory? _category;
  VehicleType? _vehicleType;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GarageController controller = GarageScope.of(context);
    final AppSettings settings = controller.settings;
    final List<HowToGuide> guides = controller.guides.where((HowToGuide g) {
      final bool matchesText = _query.isEmpty ||
          g.title.toLowerCase().contains(_query) ||
          g.summary.toLowerCase().contains(_query) ||
          g.category.label.toLowerCase().contains(_query);
      final bool matchesCategory =
          _category == null || g.category == _category;
      final bool matchesVehicle =
          _vehicleType == null || g.supports(_vehicleType!);
      return matchesText && matchesCategory && matchesVehicle;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('DIY how-to guides')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          TextField(
            controller: _search,
            onChanged: (String value) =>
                setState(() => _query = value.toLowerCase().trim()),
            decoration: const InputDecoration(
              hintText: 'Search a fix (chain, oil, brakes, tyres…)',
              prefixIcon: Icon(Icons.search),
              suffixIcon: Icon(Icons.tune),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ChoiceChip(
                  label: const Text('All types'),
                  selected: _vehicleType == null,
                  onSelected: (_) =>
                      setState(() => _vehicleType = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Motorcycle'),
                  avatar: const Icon(Icons.two_wheeler, size: 16),
                  selected: _vehicleType == VehicleType.motorcycle,
                  onSelected: (_) => setState(
                      () => _vehicleType = VehicleType.motorcycle),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Scooter'),
                  avatar: const Icon(Icons.electric_scooter, size: 16),
                  selected: _vehicleType == VehicleType.scooter,
                  onSelected: (_) =>
                      setState(() => _vehicleType = VehicleType.scooter),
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
                  label: const Text('All categories'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                const SizedBox(width: 8),
                for (final ServiceCategory category in ServiceCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category.label),
                      selected: _category == category,
                      onSelected: (_) =>
                          setState(() => _category = category),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (guides.isEmpty)
            const EmptyState(
              icon: Icons.video_library_outlined,
              title: 'No guides found',
              message: 'Try another keyword or clear the filters.',
            )
          else
            ...guides.map((HowToGuide guide) {
              final List<int> done =
                  settings.completedGuideSteps[guide.id] ?? <int>[];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          GuideDetailScreen(guide: guide),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                guide.category.icon,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    guide.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    guide.category.label,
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
                            const Icon(Icons.play_circle_filled, size: 28),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          guide.summary,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            _Pill(
                              icon: Icons.schedule_outlined,
                              label: '${guide.durationMin} min',
                            ),
                            _Pill(
                              icon: Icons.savings_outlined,
                              label: 'Save ~${Formatters.money(
                                guide.estSavingAmount,
                                symbol: settings.currencySymbol,
                              )}',
                            ),
                            _Pill(
                              icon: Icons.engineering_outlined,
                              label: guide.difficulty,
                            ),
                            if (done.isNotEmpty)
                              _Pill(
                                icon: Icons.checklist,
                                label: '${done.length}/${guide.steps.length} steps',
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
