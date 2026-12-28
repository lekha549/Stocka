import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await ServiceLocator.createInventoryController();
  final authController = await ServiceLocator.createAuthController();
  // Kick off local data hydration in parallel while the splash animation plays.
  controller.loadAll();
  runApp(
    StockaApp(
      controller: controller,
      authController: authController,
    ),
  );
}
