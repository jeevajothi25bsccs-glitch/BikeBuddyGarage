import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/garage_scope.dart';
import '../../../data/models/vehicle.dart';
import '../../../state/garage_controller.dart';

class VehicleFormSheet extends StatefulWidget {
  const VehicleFormSheet({super.key, this.existing});

  final Vehicle? existing;

  static Future<void> show(
    BuildContext context, {
    Vehicle? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) =>
          VehicleFormSheet(existing: existing),
    );
  }

  @override
  State<VehicleFormSheet> createState() => _VehicleFormSheetState();
}

class _VehicleFormSheetState extends State<VehicleFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _makeModel;
  late final TextEditingController _year;
  late final TextEditingController _cc;
  late final TextEditingController _plate;
  late final TextEditingController _odometer;
  late final TextEditingController _dailyKm;
  late final TextEditingController _frontPsi;
  late final TextEditingController _rearPsi;
  late VehicleType _type;
  String? error;

  @override
  void initState() {
    super.initState();
    final Vehicle? v = widget.existing;
    _name = TextEditingController(text: v?.name ?? '');
    _makeModel = TextEditingController(text: v?.makeModel ?? '');
    _year = TextEditingController(
        text: (v?.year ?? DateTime.now().year).toString());
    _cc = TextEditingController(text: (v?.engineCc ?? 150).toString());
    _plate = TextEditingController(text: v?.plateNumber ?? '');
    _odometer = TextEditingController(
        text: (v?.odometerKm ?? 0).round().toString());
    _dailyKm = TextEditingController(
        text: (v?.avgDailyKm ?? 25).round().toString());
    _frontPsi =
        TextEditingController(text: (v?.frontTyrePsi ?? 30).toString());
    _rearPsi = TextEditingController(text: (v?.rearTyrePsi ?? 32).toString());
    _type = v?.type ?? VehicleType.motorcycle;
  }

  @override
  void dispose() {
    _name.dispose();
    _makeModel.dispose();
    _year.dispose();
    _cc.dispose();
    _plate.dispose();
    _odometer.dispose();
    _dailyKm.dispose();
    _frontPsi.dispose();
    _rearPsi.dispose();
    super.dispose();
  }

  void save() {
    if (_name.text.trim().isEmpty || _makeModel.text.trim().isEmpty) {
      setState(() => error = 'Enter a name and make/model');
      return;
    }
    final double? odo = double.tryParse(_odometer.text.trim());
    final double? daily = double.tryParse(_dailyKm.text.trim());
    if (odo == null || odo < 0 || daily == null || daily <= 0) {
      setState(() => error = 'Enter a valid odometer and daily km');
      return;
    }
    final GarageController controller = GarageScope.of(context);
    final Vehicle vehicle = Vehicle(
      id: widget.existing?.id ??
          'veh-${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      type: _type,
      makeModel: _makeModel.text.trim(),
      year: int.tryParse(_year.text.trim()) ?? DateTime.now().year,
      engineCc: int.tryParse(_cc.text.trim()) ?? 150,
      plateNumber: _plate.text.trim(),
      odometerKm: odo,
      avgDailyKm: daily,
      frontTyrePsi: int.tryParse(_frontPsi.text.trim()) ?? 30,
      rearTyrePsi: int.tryParse(_rearPsi.text.trim()) ?? 32,
      updatedAt: DateTime.now(),
    );
    if (widget.existing == null) {
      controller.addVehicle(vehicle);
    } else {
      controller.updateVehicle(vehicle);
    }
    Navigator.of(context).pop();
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
            Text(
              widget.existing == null ? 'Add vehicle' : 'Edit vehicle',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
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
              selected: <VehicleType>{_type},
              onSelectionChanged: (Set<VehicleType> selected) =>
                  setState(() => _type = selected.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Garage name'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _makeModel,
              decoration: const InputDecoration(labelText: 'Make & model'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _year,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Year'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cc,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Engine cc'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _plate,
              decoration: const InputDecoration(labelText: 'Plate number'),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _odometer,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Odometer (km)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _dailyKm,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Avg km / day'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _frontPsi,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Front tyre PSI'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _rearPsi,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Rear tyre PSI'),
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
              child: const Text('Save vehicle'),
            ),
          ],
        ),
      ),
    );
  }
}
