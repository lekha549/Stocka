import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app/app.dart';
import 'package:stocka/app/di/service_locator.dart';
import 'package:stocka/core/constants/app_constants.dart';
import 'package:stocka/core/constants/app_strings.dart';
import 'package:stocka/core/widgets/stocka_logo_mark.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Splash transitions to Login with validation, toggle, and auth',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    final authController = await ServiceLocator.createAuthController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      StockaApp(controller: controller, authController: authController),
    );
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(StockaLogoMark), findsOneWidget);
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.appTagline), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    // Finish splash animation -> lands on LoginPage
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    // Submitting empty form triggers validation errors
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Fill invalid email & short password
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'not-an-email',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );

    // Show/hide password toggle works
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Valid login proceeds to Dashboard
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@stocka.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Log In'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Inventory Overview'), findsOneWidget);
  });

  testWidgets('Stocka dashboard renders imagery and navigates across tabs',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
      AppConstants.rememberedEmailKey: 'alex@stocka.app',
    });
    final controller = await ServiceLocator.createInventoryController();
    final authController = await ServiceLocator.createAuthController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      StockaApp(
        controller: controller,
        authController: authController,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stocka'), findsOneWidget);
    expect(find.text('Inventory Overview'), findsOneWidget);
    expect(find.text('Total SKUs'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));

    // Switch to Inventory tab
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Stock List'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));

    // Search filters results
    await tester.enterText(find.byType(TextField), 'Scanner');
    await tester.pumpAndSettle();
    expect(find.text('Wireless Barcode Scanner'), findsOneWidget);
    expect(find.text('USB-C Fast Charger 65W'), findsNothing);

    // Switch to Activity tab
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Movement History'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));

    // Switch to Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Workspace Settings'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));
  });

  testWidgets('Stocka uses NavigationRail on wide tablet/desktop widths',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
    });
    final controller = await ServiceLocator.createInventoryController();
    final authController = await ServiceLocator.createAuthController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      StockaApp(
        controller: controller,
        authController: authController,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
