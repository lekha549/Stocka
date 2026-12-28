import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app/app.dart';
import 'package:stocka/app/di/service_locator.dart';

void main() {
  testWidgets('Stocka dashboard renders and navigates across tabs', (tester) async {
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

    // Switch to Inventory tab
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('USB-C Fast Charger 65W'), findsOneWidget);

    // Search filters results
    await tester.enterText(find.byType(TextField), 'Scanner');
    await tester.pumpAndSettle();
    expect(find.text('Wireless Barcode Scanner'), findsOneWidget);
    expect(find.text('USB-C Fast Charger 65W'), findsNothing);

    // Switch to Activity tab
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Stock Activity'), findsOneWidget);

    // Switch to Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Theme Mode'), findsOneWidget);
    expect(find.text('Restore Sample Inventory'), findsOneWidget);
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
