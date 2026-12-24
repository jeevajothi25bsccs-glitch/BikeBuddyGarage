import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/garage_scope.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/how_to_guide.dart';
import '../../state/garage_controller.dart';

class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({super.key, required this.guide});

  final HowToGuide guide;

  Future<void> _openVideo(BuildContext context) async {
    final Uri uri = Uri.parse(guide.videoUrl);
    final bool opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $uri')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final GarageController controller = GarageScope.of(context);
    final AppSettings settings = controller.settings;
    final List<int> completed =
        settings.completedGuideSteps[guide.id] ?? <int>[];
    final int percent =
        ((completed.length / guide.steps.length) * 100).round();

    return Scaffold(
      appBar: AppBar(title: Text(guide.category.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(guide.title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(guide.summary, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.play_circle_fill,
                          size: 32,
                          color: theme.colorScheme.onPrimaryContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Watch how-to video',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Opens a curated video tutorial search in your browser. '
                    'Follow the offline checklist below as you work.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer
                          .withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _openVideo(context),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Open video guide'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _InfoTile(
                  icon: Icons.schedule_outlined,
                  label: 'Time',
                  value: '${guide.durationMin} min',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.savings_outlined,
                  label: 'Est. saving',
                  value: Formatters.money(guide.estSavingAmount,
                      symbol: settings.currencySymbol),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.engineering_outlined,
                  label: 'Difficulty',
                  value: guide.difficulty,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Tools you need',
            subtitle: '${guide.tools.length} items',
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: guide.tools.map((String tool) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.handyman_outlined, size: 18),
                        const SizedBox(width: 10),
                        Expanded(child: Text(tool)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Step-by-step checklist',
            subtitle: '$percent% complete · saved offline',
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(value: percent / 100, minHeight: 6),
          ),
          const SizedBox(height: 12),
          ...guide.steps.asMap().entries.map((MapEntry<int, GuideStep> entry) {
            final int index = entry.key;
            final GuideStep step = entry.value;
            final bool done = completed.contains(index);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: CheckboxListTile(
                value: done,
                onChanged: (_) => controller.toggleGuideStep(
                  guide.id,
                  index,
                  guide.steps.length,
                ),
                title: Text(
                  '${index + 1}. ${step.title}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(step.detail),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
