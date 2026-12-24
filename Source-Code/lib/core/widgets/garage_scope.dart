import 'package:material_ui/material_ui.dart';

import '../../state/garage_controller.dart';

/// InheritedNotifier providing the GarageController without extra dependencies.
class GarageScope extends InheritedNotifier<GarageController> {
  const GarageScope({
    super.key,
    required GarageController controller,
    required super.child,
  }) : super(notifier: controller);

  static GarageController of(BuildContext context) {
    final GarageScope? scope =
        context.dependOnInheritedWidgetOfExactType<GarageScope>();
    assert(scope != null, 'GarageScope not found in widget tree');
    return scope!.notifier!;
  }
}
