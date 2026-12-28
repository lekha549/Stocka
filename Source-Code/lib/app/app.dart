import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/inventory/presentation/controllers/inventory_controller.dart';
import '../../features/inventory/presentation/pages/home_shell_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';

/// Root Material 3 application widget wiring Splash → Login → Home flow.
class StockaApp extends StatefulWidget {
  const StockaApp({
    super.key,
    required this.controller,
    required this.authController,
    this.showSplash = true,
  });

  final InventoryController controller;
  final AuthController authController;
  final bool showSplash;

  @override
  State<StockaApp> createState() => _StockaAppState();
}

class _StockaAppState extends State<StockaApp> {
  late bool _showingSplash = widget.showSplash;

  void _finishSplash() {
    if (!mounted || !_showingSplash) return;
    setState(() => _showingSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    final merged = Listenable.merge([widget.controller, widget.authController]);

    return ListenableBuilder(
      listenable: merged,
      builder: (context, _) {
        final Widget screen;
        if (_showingSplash) {
          screen = SplashPage(
            key: const ValueKey('stocka-splash'),
            onFinished: _finishSplash,
          );
        } else if (!widget.authController.isAuthenticated) {
          screen = LoginPage(
            key: const ValueKey('stocka-login'),
            authController: widget.authController,
          );
        } else {
          screen = HomeShellPage(
            key: const ValueKey('stocka-home'),
            controller: widget.controller,
            authController: widget.authController,
          );
        }

        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: widget.controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: screen,
          ),
        );
      },
    );
  }
}
