import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/garage_scope.dart';
import '../../../data/models/service_reminder.dart';
import '../../../state/garage_controller.dart';

class ReminderEditorSheet extends StatefulWidget {
  const ReminderEditorSheet({super.key, required this.reminder});

  final ServiceReminder reminder;

  static Future<void> show(
    BuildContext context, {
    required ServiceReminder reminder,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) =>
          ReminderEditorSheet(reminder: reminder),
    );
  }

  @override
  State<ReminderEditorSheet> createState() => _ReminderEditorSheetState();
}

class _ReminderEditorSheetState extends State<ReminderEditorSheet> {
  late final TextEditingController _km;
  late final TextEditingController _days;
  late final TextEditingController _leadKm;
  late final TextEditingController _leadDays;
  bool _active = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _km = TextEditingController(
        text: widget.reminder.intervalKm?.round().toString() ?? '');
    _days = TextEditingController(
        text: widget.reminder.intervalDays?.toString() ?? '');
    _leadKm = TextEditingController(
        text: widget.reminder.leadKm.round().toString());
    _leadDays = TextEditingController(
        text: widget.reminder.leadDays.toString());
    _active = widget.reminder.isActive;
  }

  @override
  void dispose() {
    _km.dispose();
    _days.dispose();
    _leadKm.dispose();
    _leadDays.dispose();
    super.dispose();
  }

  void save() {
    final double? km = double.tryParse(_km.text.trim());
    final int? days = int.tryParse(_days.text.trim());
    final double leadKm = double.tryParse(_leadKm.text.trim()) ?? 200;
    final int leadDays = int.tryParse(_leadDays.text.trim()) ?? 7;
    if ((km == null || km <= 0) && (days == null || days <= 0)) {
      setState(() => error = 'Set at least one km or days interval');
      return;
    }
    final GarageController controller = GarageScope.of(context);
    controller.saveReminder(
      widget.reminder.copyWith(
        intervalKm: km != null && km > 0 ? km : null,
        clearIntervalKm: km == null || km <= 0,
        intervalDays: days != null && days > 0 ? days : null,
        clearIntervalDays: days == null || days <= 0,
        leadKm: leadKm >= 0 ? leadKm : 200,
        leadDays: leadDays >= 0 ? leadDays : 7,
        isActive: _active,
      ),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder interval updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Edit reminder', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${widget.reminder.title} · ${widget.reminder.category.label}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _km,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Every X km',
                      helperText: 'Leave blank for time only',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _days,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Every Y days',
                      helperText: 'Leave blank for km only',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _leadKm,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Warn before (km)',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _leadDays,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Warn before (days)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reminder active'),
              subtitle: const Text('Include in due alerts'),
              value: _active,
              onChanged: (bool value) => setState(() => _active = value),
            ),
            if (error != null)
              Text(error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: save,
              child: const Text('Save reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
