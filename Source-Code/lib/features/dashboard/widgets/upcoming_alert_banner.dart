import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/status_badge.dart';
import '../../../core/utils/reminder_calculator.dart';

class UpcomingAlertBanner extends StatelessWidget {
  const UpcomingAlertBanner({
    super.key,
    required this.evaluation,
    required this.title,
    required this.urgentCount,
    required this.onTap,
  });

  final ReminderEvaluation evaluation;
  final String title;
  final int urgentCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color color = evaluation.status == ReminderStatus.overdue
        ? theme.colorScheme.error
        : Color.lerp(theme.colorScheme.tertiary, Colors.amber, 0.6)!;
    final bool overdue = evaluation.status == ReminderStatus.overdue;

    return Material(
      color: color.withValues(alpha: isDark ? 0.18 : 0.12),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  overdue ? Icons.warning_amber_rounded : Icons.notifications_active_outlined,
                  color: color,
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
                            urgentCount > 1
                                ? '$urgentCount services need attention'
                                : (overdue ? 'Service overdue' : 'Service due soon'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                        StatusBadge(
                          status: evaluation.statusKey,
                          label: evaluation.statusLabel,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$title · ${evaluation.primaryMessage}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
