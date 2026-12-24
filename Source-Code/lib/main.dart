import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories/garage_repository.dart';
import 'data/repositories/local_storage_service.dart';
import 'state/garage_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferencesStore store =
      await SharedPreferencesStore.create();
  final GarageController controller =
      GarageController(GarageRepository(store));
  runApp(BikeBuddyGarageApp(controller: controller));
}
