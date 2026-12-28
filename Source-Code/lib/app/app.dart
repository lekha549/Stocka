import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../features/inventory/presentation/controllers/inventory_controller.dart';
import '../../features/inventory/presentation/pages/home_shell_page.dart';

/// Root Material 3 application widget for Stocka.
class StockaApp extends StatelessWidget {
  const StockaApp({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.themeMode,
          home: HomeShellPage(controller: controller),
        );
      },
    );
  }
}
