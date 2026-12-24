import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/vehicle.dart';

class OdometerDialog extends StatefulWidget {
  const OdometerDialog({
    super.key,
    required this.vehicle,
    required this.unit,
    required this.onSave,
  });

  final Vehicle vehicle;
  final String unit;
  final ValueChanged<double> onSave;

  static Future<void> show(
    BuildContext context, {
    required Vehicle vehicle,
    required String unit,
    required ValueChanged<double> onSave,
  }) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) => OdometerDialog(
        vehicle: vehicle,
        unit: unit,
        onSave: onSave,
      ),
    );
  }

  @override
  State<OdometerDialog> createState() => _OdometerDialogState();
}

class _OdometerDialogState extends State<OdometerDialog> {
  late final TextEditingController _controller;
  String? error;

  @override
  void initState() {
    super.initState();
    final double display = widget.unit == 'mi'
        ? widget.vehicle.odometerKm * 0.621371
        : widget.vehicle.odometerKm;
    _controller = TextEditingController(text: display.round().toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void submit() {
    final double? parsed = double.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 0) {
      setState(() => error = 'Enter a valid ${widget.unit} reading');
      return;
    }
    final double km = Formatters.toKm(parsed, unit: widget.unit);
    if (km + 1 < widget.vehicle.odometerKm) {
      setState(() => error =
          'New reading cannot be lower than ${Formatters.distance(widget.vehicle.odometerKm, unit: widget.unit)}');
      return;
    }
    widget.onSave(km);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Update odometer'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${widget.vehicle.name} · current ${Formatters.distance(widget.vehicle.odometerKm, unit: widget.unit)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Reading (${widget.unit})',
              errorText: error,
            ),
            onSubmitted: (_) => submit(),
          ),
          const SizedBox(height: 8),
          Text(
            'Every km-based reminder recalculates immediately.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: submit,
          child: const Text('Save reading'),
        ),
      ],
    );
  }
}
