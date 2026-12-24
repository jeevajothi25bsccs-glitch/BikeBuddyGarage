import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/garage_scope.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/service_record.dart';
import '../../../data/models/service_reminder.dart';
import '../../../data/models/vehicle.dart';
import '../../../state/garage_controller.dart';

class LogServiceSheet extends StatefulWidget {
  const LogServiceSheet({
    super.key,
    required this.vehicle,
    this.initialCategory,
    this.initialTitle,
  });

  final Vehicle vehicle;
  final ServiceCategory? initialCategory;
  final String? initialTitle;

  static Future<void> show(
    BuildContext context, {
    required Vehicle vehicle,
    ServiceCategory? initialCategory,
    String? initialTitle,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => LogServiceSheet(
        vehicle: vehicle,
        initialCategory: initialCategory,
        initialTitle: initialTitle,
      ),
    );
  }

  @override
  State<LogServiceSheet> createState() => _LogServiceSheetState();
}

class _LogServiceSheetState extends State<LogServiceSheet> {
  late ServiceCategory _category =
      widget.initialCategory ?? ServiceCategory.chainLube;
  late final TextEditingController _title;
  late final TextEditingController _odometer;
  late final TextEditingController _cost;
  late final TextEditingController _mechanic;
  late final TextEditingController _notes;
  late final TextEditingController _brakePad;
  late final TextEditingController _tread;
  late final TextEditingController _psi;
  DateTime _date = DateTime.now();
  String? error;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle ?? '');
    _odometer =
        TextEditingController(text: widget.vehicle.odometerKm.round().toString());
    _cost = TextEditingController(text: '0');
    _mechanic = TextEditingController();
    _notes = TextEditingController();
    _brakePad = TextEditingController();
    _tread = TextEditingController();
    _psi = TextEditingController();
  }

  @override
  void dispose() {
    _title.dispose();
    _odometer.dispose();
    _cost.dispose();
    _mechanic.dispose();
    _notes.dispose();
    _brakePad.dispose();
    _tread.dispose();
    _psi.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void save() {
    final double? odo = double.tryParse(_odometer.text.trim());
    final double? cost = double.tryParse(_cost.text.trim());
    if (odo == null || odo < 0 || cost == null || cost < 0) {
      setState(() => error = 'Enter valid odometer and cost values');
      return;
    }
    final String title = _title.text.trim().isEmpty
        ? _category.label
        : _title.text.trim();
    final GarageController controller = GarageScope.of(context);
    controller.logService(
      ServiceRecord(
        id: 'rec-${DateTime.now().microsecondsSinceEpoch}',
        vehicleId: widget.vehicle.id,
        category: _category,
        title: title,
        performedAt: _date,
        odometerKm: odo,
        cost: cost,
        mechanicName: _mechanic.text.trim().isEmpty
            ? null
            : _mechanic.text.trim(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        brakePadPct: int.tryParse(_brakePad.text.trim()),
        tyreTreadMm: double.tryParse(_tread.text.trim()),
        tyrePsi: int.tryParse(_psi.text.trim()),
      ),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged $title — reminder reset')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppSettings settings = GarageScope.of(context).settings;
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
            Text('Log completed service', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              '${widget.vehicle.name} · resets the matching km and time reminder',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ServiceCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: ServiceCategory.values
                  .map((ServiceCategory c) => DropdownMenuItem<ServiceCategory>(
                        value: c,
                        child: Text(c.label),
                      ))
                  .toList(),
              onChanged: (ServiceCategory? value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Work done'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: InkWell(
                    onTap: pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Date'),
                      child: Text(Formatters.date(_date)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _odometer,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Odometer (${settings.unitLabel})',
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
                    controller: _cost,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Cost (${settings.currencySymbol})',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _mechanic,
                    decoration: const InputDecoration(
                      labelText: 'Mechanic / DIY',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Text(
              'Health readings (optional)',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _brakePad,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Brake pad %'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _tread,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Tread mm'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _psi,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tyre PSI'),
                  ),
                ),
              ],
            ),
            if (error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: save,
              child: const Text('Save service log'),
            ),
          ],
        ),
      ),
    );
  }
}
