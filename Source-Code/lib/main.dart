import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await ServiceLocator.createInventoryController();
  await controller.loadAll();
  runApp(StockaApp(controller: controller));
}
