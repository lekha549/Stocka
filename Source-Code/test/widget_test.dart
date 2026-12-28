import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app/app.dart';
import 'package:stocka/app/di/service_locator.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Stocka dashboard renders imagery and navigates across tabs',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    // Compact mobile viewport
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(StockaApp(controller: controller));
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
    expect(find.text('Theme Mode'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));
  });

  testWidgets('Stocka uses NavigationRail on wide tablet/desktop widths',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(StockaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
