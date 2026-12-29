import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app/app.dart';
import 'package:stocka/app/di/service_locator.dart';
import 'package:stocka/core/constants/app_constants.dart';
import 'package:stocka/core/constants/app_strings.dart';
import 'package:stocka/core/widgets/app_card.dart';
import 'package:stocka/core/widgets/stock_status_badge.dart';
import 'package:stocka/core/widgets/stocka_logo_mark.dart';
import 'package:stocka/features/inventory/domain/entities/product.dart';
import 'package:stocka/features/inventory/domain/entities/stock_movement.dart';
import 'package:stocka/features/inventory/domain/entities/stocka_notification.dart';
import 'package:stocka/features/inventory/presentation/pages/add_edit_product_page.dart';
import 'package:stocka/features/inventory/presentation/pages/alerts_page.dart';
import 'package:stocka/features/inventory/presentation/pages/inventory_page.dart';
import 'package:stocka/features/inventory/presentation/pages/notifications_page.dart';
import 'package:stocka/features/inventory/presentation/pages/product_detail_page.dart';
import 'package:stocka/features/inventory/presentation/pages/stock_management_page.dart';
import 'package:stocka/features/inventory/presentation/widgets/stock_item_picker_sheet.dart';
import 'package:stocka/features/inventory/presentation/widgets/delete_product_dialog.dart';
import 'package:stocka/features/inventory/presentation/widgets/inventory_filter_sheet.dart';
import 'package:stocka/features/inventory/presentation/widgets/inventory_product_card.dart';
import 'package:stocka/features/inventory/presentation/widgets/product_image.dart';
import 'package:stocka/features/inventory/presentation/widgets/product_list_tile.dart';

Future<void> scrollCenter(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final states = find
        .byType(Scrollable)
        .evaluate()
        .where((e) {
          final s = e.widget as Scrollable;
          return s.axisDirection == AxisDirection.down ||
              s.axisDirection == AxisDirection.up;
        })
        .map((e) => (e as StatefulElement).state as ScrollableState)
        .where((s) => s.position.hasContentDimensions)
        .toList()
      ..sort(
        (a, b) => (b.position.maxScrollExtent - b.position.minScrollExtent)
            .compareTo(a.position.maxScrollExtent - a.position.minScrollExtent),
      );
    if (states.isNotEmpty) {
      final position = states.first.position;
      for (final direction in <double>[1, -1]) {
        var guard = 0;
        while (finder.evaluate().isEmpty && guard < 100) {
          final next = (position.pixels + direction * 250).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          );
          if ((next - position.pixels).abs() < 0.5) break;
          position.jumpTo(next);
          await tester.pump();
          guard++;
        }
        if (finder.evaluate().isNotEmpty) break;
      }
    }
  }
  if (finder.evaluate().isNotEmpty) {
    await Scrollable.ensureVisible(
      finder.evaluate().first,
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
  }
}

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
    expect(find.text('Total Stock'), findsOneWidget);
    expect(find.text('Available Items'), findsOneWidget);
    expect(find.text('Low Stock'), findsOneWidget);
    expect(find.text('Expired Items'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));
    await tester.dragUntilVisible(
      find.text('Recent Activity'),
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.text('Recent Activity'), findsOneWidget);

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

    // Switch to Alerts tab
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Alerts & Warnings'), findsOneWidget);
    expect(find.text('Expired'), findsWidgets);
    expect(find.byType(Image), findsAtLeastNWidgets(1));

    // Switch to Safety Guide tab
    await tester.tap(find.text('Safety Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Illustrated Safety Guides'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));
    await scrollCenter(tester, find.text('Daily Safety Checklist'));
    expect(find.text('Daily Safety Checklist'), findsOneWidget);
    await scrollCenter(tester, find.text('Safe Handling'));
    expect(find.text('Safe Handling'), findsOneWidget);

    // Switch to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Account Details'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(1));

    // Return to Home tab
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Inventory Overview'), findsOneWidget);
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
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.destinations, hasLength(5));
  });

  testWidgets('SignUp screen validates all fields and registers user',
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
      StockaApp(
        controller: controller,
        authController: authController,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    // Navigate from Login to Sign Up
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);

    // Trigger empty validation
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

    // Fill fields with mismatched confirm password
    await tester.enterText(find.byType(TextFormField).at(0), 'Priya Nair');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'priya@stocka.app',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      '+91 98765 43210',
    );
    await tester.enterText(find.byType(TextFormField).at(3), 'secret123');
    await tester.enterText(find.byType(TextFormField).at(4), 'different');
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    // Fix confirm password and register -> enters Dashboard
    await tester.enterText(find.byType(TextFormField).at(4), 'secret123');
    await tester.ensureVisible(find.text('Register'));
    await tester.tap(find.text('Register'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Inventory Overview'), findsOneWidget);
    expect(authController.currentUser?.displayName, 'Priya Nair');
    expect(authController.currentUser?.phone, '+91 98765 43210');
  });

  testWidgets('Expired Items KPI filters inventory to expired products',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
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

    expect(controller.summary.availableItems, 5);
    expect(controller.summary.lowStockCount, 3);
    expect(controller.summary.expiredCount, 2);

    await tester.ensureVisible(find.text('Expired Items'));
    await tester.tap(find.text('Expired Items'));
    await tester.pumpAndSettle();

    expect(controller.expiredOnly, isTrue);
    expect(find.text('Thermal Shipping Labels'), findsOneWidget);
    expect(find.text('Heavy-Duty Packing Tape'), findsOneWidget);
    expect(find.text('USB-C Fast Charger 65W'), findsNothing);
  });

  testWidgets('Add item form saves name, category, quantity, location, expiry and image',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: AddEditProductPage(
          controller: controller,
          pickImagePath: () async => 'C:/photos/widget-item.png',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upload Product Image'), findsOneWidget);
    expect(find.text('Product Name *'), findsOneWidget);
    expect(find.text('Category *'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Quantity *'), findsOneWidget);
    expect(find.text('Location *'), findsOneWidget);
    expect(find.text('Expiry Date (optional)'), findsOneWidget);

    await tester.tap(find.text('Upload Product Image'));
    await tester.pumpAndSettle();
    expect(find.text('Image attached'), findsOneWidget);
    expect(find.text('widget-item.png'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product Name *'),
      'Emergency Water Pack',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'SKU *'),
      'WTR-100',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity *'),
      '48',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Unit Price (\$) *'),
      '2.50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location *'),
      'Aisle C · Bin 7',
    );

    final waterCategory = find.text('Water');
    await tester.ensureVisible(waterCategory);
    await tester.pumpAndSettle();
    await tester.tap(waterCategory);
    await tester.pumpAndSettle();

    final expiryField =
        find.widgetWithText(TextFormField, 'Expiry Date (optional)');
    await tester.ensureVisible(expiryField);
    await tester.tap(expiryField);
    await tester.pumpAndSettle();
    final okButton = find.widgetWithText(TextButton, 'OK');
    if (okButton.evaluate().isNotEmpty) {
      await tester.tap(okButton.last);
      await tester.pumpAndSettle();
    }

    final createButton = find.text('Create Product');
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    final saved = controller.products.firstWhere(
      (p) => p.sku == 'WTR-100',
      orElse: () => throw StateError('Product was not saved'),
    );
    expect(saved.name, 'Emergency Water Pack');
    expect(saved.category, 'Water');
    expect(saved.quantity, 48);
    expect(saved.location, 'Aisle C · Bin 7');
    expect(saved.expiryDate, isNotNull);
    expect(saved.imagePath, 'C:/photos/widget-item.png');
  });

  testWidgets('Image-based categories filter inventory from category cards',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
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

    expect(
      AppConstants.categories,
      ['Food', 'Water', 'Medicine', 'First Aid', 'Clothing', 'Equipment', 'Others'],
    );

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    expect(find.text('Browse by Category'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);

    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    expect(controller.selectedCategory, 'Water');
    expect(find.text('Bottled Drinking Water (24 Pack)'), findsOneWidget);
    expect(find.text('Canned Food Variety Pack'), findsNothing);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(controller.selectedCategory, 'All');
    expect(find.text('Canned Food Variety Pack'), findsOneWidget);
  });

  testWidgets('Inventory view displays photos, names, quantities and stock status',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: InventoryPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProductImage), findsWidgets);
    expect(find.byType(StockStatusBadge), findsWidgets);
    expect(find.text('Canned Food Variety Pack'), findsOneWidget);
    expect(find.text('48'), findsOneWidget);

    final inStockChip = find.widgetWithText(FilterChip, 'In Stock');
    await tester.ensureVisible(inStockChip);
    await tester.tap(inStockChip);
    await tester.pumpAndSettle();
    expect(controller.statusFilter, StockStatus.inStock);
    expect(
      find.descendant(
        of: find.byType(StockStatusBadge),
        matching: find.text('In Stock'),
      ),
      findsWidgets,
    );

    await tester.tap(find.byTooltip('Grid view'));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryProductCard), findsWidgets);
    expect(find.byType(ProductImage), findsWidgets);

    controller.setStatusFilter(null);
    controller.setExpiredOnly(true);
    await tester.pumpAndSettle();
    expect(find.text('Expired'), findsWidgets);
    expect(find.text('Thermal Shipping Labels'), findsOneWidget);
  });

  testWidgets('Item search and category filter sheet filter items and reset',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: InventoryPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField).first;
    await tester.enterText(searchField, 'water pack');
    await tester.pumpAndSettle();

    expect(controller.searchQuery, 'water pack');
    expect(controller.hasActiveFilters, isTrue);
    expect(find.text('Bottled Drinking Water (24 Pack)'), findsOneWidget);
    expect(find.text('Canned Food Variety Pack'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(controller.searchQuery, isEmpty);
    expect(find.text('Canned Food Variety Pack'), findsOneWidget);

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryFilterSheet), findsOneWidget);
    expect(find.text('Search & Filters'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Stock Status'), findsOneWidget);

    final medicineChip = find.descendant(
      of: find.byType(InventoryFilterSheet),
      matching: find.text('Medicine'),
    );
    await tester.tap(medicineChip);
    await tester.pumpAndSettle();

    final applyButton = find.widgetWithText(
      FilledButton,
      'Apply Filters',
    );
    await tester.ensureVisible(applyButton);
    await tester.tap(applyButton);
    await tester.pumpAndSettle();

    expect(controller.selectedCategory, 'Medicine');
    expect(controller.activeFilterCount, 1);
    expect(find.text('Paracetamol 500mg Tablets'), findsOneWidget);
    expect(find.text('Canned Food Variety Pack'), findsNothing);

    await tester.enterText(searchField, 'water');
    await tester.pumpAndSettle();
    expect(find.text('No matching products'), findsOneWidget);
    final clearFiltersButton = find.widgetWithText(
      FilledButton,
      'Clear filters',
    );
    await tester.ensureVisible(clearFiltersButton);
    await tester.pumpAndSettle();
    expect(clearFiltersButton, findsOneWidget);

    await tester.tap(clearFiltersButton);
    await tester.pumpAndSettle();

    expect(controller.selectedCategory, 'All');
    expect(controller.searchQuery, isEmpty);
    expect(controller.hasActiveFilters, isFalse);
    expect(controller.activeFilterCount, 0);
    expect(find.text('Canned Food Variety Pack'), findsOneWidget);

    controller.setSearchQuery('scanner');
    expect(controller.filteredProducts.length, 1);
    expect(controller.filteredProducts.first.name, 'Wireless Barcode Scanner');
    controller.setSelectedCategory('Water');
    expect(controller.filteredProducts, isEmpty);
  });

  testWidgets('Edit inventory details from list and detail pages saves changes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();
    final target = controller.products.firstWhere(
      (p) => p.name == 'Canned Food Variety Pack',
    );

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: InventoryPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    final targetTile = find.widgetWithText(
      ProductListTile,
      'Canned Food Variety Pack',
    );
    final editButton = find.descendant(
      of: targetTile,
      matching: find.byTooltip('Edit item'),
    );
    await tester.ensureVisible(editButton);
    await tester.pumpAndSettle();
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.text('Edit Product'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product Name *'),
      'Organic Food Pack',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity *'),
      '75',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location *'),
      'Aisle Z · Bin 12',
    );

    final saveButton = find.widgetWithText(FilledButton, 'Save Changes');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Edit Product'), findsNothing);
    final updated = controller.findById(target.id)!;
    expect(updated.name, 'Organic Food Pack');
    expect(updated.quantity, 75);
    expect(updated.location, 'Aisle Z · Bin 12');

    await tester.scrollUntilVisible(
      find.text('Organic Food Pack'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Organic Food Pack'), findsOneWidget);

    await tester.tap(find.text('Organic Food Pack'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Item Details'), findsOneWidget);
    await tester.tap(find.text('Edit Item Details'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Product'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product Name *'),
      'Discarded Name',
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(controller.findById(target.id)!.name, 'Organic Food Pack');
    expect(find.text('Edit Item Details'), findsOneWidget);
  });

  testWidgets('Delete option asks confirmation and removes item on confirm',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();
    final target = controller.products.firstWhere(
      (p) => p.name == 'Bottled Drinking Water (24 Pack)',
    );

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: InventoryPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    Finder deleteIconInTile() => find.descendant(
          of: find.widgetWithText(
            ProductListTile,
            'Bottled Drinking Water (24 Pack)',
          ),
          matching: find.byTooltip('Delete item'),
        );

    final firstDeleteIcon = deleteIconInTile();
    await tester.ensureVisible(firstDeleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(firstDeleteIcon);
    await tester.pumpAndSettle();

    expect(find.byType(DeleteProductDialog), findsOneWidget);
    expect(find.text('Delete item?'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DeleteProductDialog),
        matching: find.text('Bottled Drinking Water (24 Pack)'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(controller.findById(target.id), isNotNull);
    expect(find.byType(DeleteProductDialog), findsNothing);

    final secondDeleteIcon = deleteIconInTile();
    await tester.ensureVisible(secondDeleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(secondDeleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(controller.findById(target.id), isNull);
    expect(find.byType(DeleteProductDialog), findsNothing);
    expect(find.text('Deleted "Bottled Drinking Water (24 Pack)"'), findsOneWidget);

    final otherName = 'Canned Food Variety Pack';
    final otherTile = find.widgetWithText(ProductListTile, otherName);
    await tester.ensureVisible(otherTile);
    await tester.pumpAndSettle();
    await tester.tap(otherTile);
    await tester.pumpAndSettle();

    expect(find.text('Delete Item'), findsOneWidget);
    await tester.ensureVisible(find.text('Delete Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Item'));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteProductDialog), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      controller.products.any((p) => p.name == otherName),
      isFalse,
    );
    expect(find.byType(ProductDetailPage, skipOffstage: false), findsNothing);
  });

  testWidgets(
      'Stock management records Stock In and Stock Out and filters transaction history',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();
    final target = controller.products.firstWhere(
      (p) => p.name == 'Canned Food Variety Pack',
    );

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: StockManagementPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stock Management'), findsOneWidget);
    expect(find.text('Stock In / Out'), findsOneWidget);
    expect(find.text('Transactions (4)'), findsOneWidget);

    final stockInQuickBtn =
        find.byTooltip('Stock In: Canned Food Variety Pack');
    await tester.ensureVisible(stockInQuickBtn);
    await tester.pumpAndSettle();
    await tester.tap(stockInQuickBtn);
    await tester.pumpAndSettle();

    expect(find.text('Adjust Stock'), findsOneWidget);
    expect(find.text('New balance: 49 pack'), findsOneWidget);

    await tester.tap(find.text('+5'));
    await tester.pumpAndSettle();
    expect(find.text('New balance: 53 pack'), findsOneWidget);

    await tester.tap(find.text('Purchase order'));
    await tester.pumpAndSettle();
    final reasonField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(1));
    expect(reasonField.controller!.text, 'Purchase order');

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Stock In'));
    await tester.pumpAndSettle();

    expect(controller.findById(target.id)!.quantity, 53);
    expect(controller.movements.length, 5);
    expect(controller.movements.first.type, MovementType.stockIn);
    expect(
      find.text('Stock In: +5 pack of Canned Food Variety Pack (now 53)'),
      findsOneWidget,
    );

    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 900),
      2000,
    );
    await tester.pumpAndSettle();
    final headerStockOut =
        find.widgetWithText(OutlinedButton, 'Stock Out');
    await tester.ensureVisible(headerStockOut);
    await tester.pumpAndSettle();
    await tester.tap(headerStockOut);
    await tester.pumpAndSettle();

    expect(find.text('Select item for Stock Out'), findsOneWidget);
    expect(find.text('Out of stock · ELC-1180'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(StockItemPickerSheet),
        matching: find.text('Canned Food Variety Pack'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Confirm Stock Out'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '8');
    await tester.pumpAndSettle();
    expect(find.text('New balance: 45 pack'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Customer order #42',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Stock Out'));
    await tester.pumpAndSettle();

    expect(controller.findById(target.id)!.quantity, 45);
    expect(controller.movements.length, 6);
    expect(controller.movements.first.type, MovementType.stockOut);

    await tester.tap(find.text('Transactions (6)'));
    await tester.pumpAndSettle();

    expect(find.text('Customer order #42'), findsOneWidget);
    expect(find.text('Purchase order'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<String>),
        matching: find.text('Stock In'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.movementFilter, MovementType.stockIn);
    expect(controller.filteredMovements.every(
      (m) => m.type == MovementType.stockIn,
    ), isTrue);
    expect(find.text('Customer order #42'), findsNothing);
    expect(find.text('PO #2026-41 received'), findsOneWidget);

    final txSearch = find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          w.decoration?.hintText ==
              'Search item, SKU or transaction note...',
    );
    expect(txSearch, findsOneWidget);
    await tester.enterText(txSearch, 'WTR-1001');
    await tester.pumpAndSettle();
    expect(find.text('PO #2026-41 received'), findsOneWidget);
    expect(find.text('Purchase order'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(controller.hasActiveMovementFilters, isFalse);
    expect(find.text('Customer order #42'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<String>),
        matching: find.text('Stock Out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.movementFilter, MovementType.stockOut);
    await tester.enterText(txSearch, 'WTR-1001');
    await tester.pumpAndSettle();
    expect(find.text('No transactions found'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(controller.hasActiveMovementFilters, isFalse);
    expect(find.text('Customer order #42'), findsOneWidget);

    await tester.ensureVisible(find.text('Customer order #42'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customer order #42'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('Stock Summary'), findsOneWidget);
  });

  testWidgets('Dashboard and Inventory expose stock in, stock out and history',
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

    expect(find.text('Stock Management'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Stock In'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Stock In'));
    await tester.pumpAndSettle();
    expect(find.text('Select item for Stock In'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(StockItemPickerSheet),
        matching: find.text('Bottled Drinking Water (24 Pack)'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Confirm Stock In'), findsOneWidget);

    await tester.tap(find.text('+25'));
    await tester.pumpAndSettle();
    expect(find.text('New balance: 85 pack'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Stock In'));
    await tester.pumpAndSettle();
    expect(controller.findById('prd-001')!.quantity, 85);

    await tester.ensureVisible(find.text('View History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View History'));
    await tester.pumpAndSettle();

    expect(find.byType(StockManagementPage), findsOneWidget);
    expect(find.text('Transactions (5)'), findsOneWidget);
    expect(find.text('PO #2026-41 received'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Stock management'));
    await tester.pumpAndSettle();
    expect(find.byType(StockManagementPage), findsOneWidget);
    expect(find.text('Stock In / Out'), findsOneWidget);
  });

  testWidgets(
      'Automatic low stock alert banner triggers on Stock Out and supports restock recovery',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
      AppConstants.rememberedEmailKey: 'alex@stocka.app',
    });
    final controller = await ServiceLocator.createInventoryController();
    final authController = await ServiceLocator.createAuthController();
    await controller.loadAll();
    final initialActive = controller.activeStockAlertCount;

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

    await tester.tap(find.byTooltip('Open alerts'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Automatic Low Stock Alerts'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Automatic Low Stock Alerts'), findsOneWidget);
    expect(find.text('Automatic Alerts'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Stock Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Stock Out'));
    await tester.pumpAndSettle();
    expect(find.text('Select item for Stock Out'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(StockItemPickerSheet),
        matching: find.text('Canned Food Variety Pack'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '40');
    await tester.pumpAndSettle();
    expect(find.text('New balance: 8 pack'), findsOneWidget);
    expect(
      find.text('Low stock alert will trigger (reorder level: 15)'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Stock Out'));
    await tester.pumpAndSettle();

    expect(controller.findById('prd-002')!.quantity, 8);
    expect(controller.activeStockAlertCount, initialActive + 1);
    expect(
      find.textContaining('Low stock alert: Canned Food Variety Pack'),
      findsOneWidget,
    );
    expect(find.text('View Alerts'), findsOneWidget);

    await tester.tap(find.text('View Alerts'));
    await tester.pumpAndSettle();

    final alertDetail = find.text('8 pack left · Reorder at 15 pack');
    await tester.scrollUntilVisible(
      alertDetail,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(controller.activeStockAlerts.first.productId, 'prd-002');
    await tester.ensureVisible(alertDetail);
    await tester.pumpAndSettle();
    expect(alertDetail, findsOneWidget);

    final alertCard = find
        .ancestor(of: alertDetail, matching: find.byType(AppCard))
        .first;
    final restockButton =
        find.descendant(of: alertCard, matching: find.text('Restock'));
    await tester.ensureVisible(restockButton);
    await tester.pumpAndSettle();
    await tester.tap(restockButton);
    await tester.pumpAndSettle();

    expect(find.text('Confirm Stock In'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '20');
    await tester.pumpAndSettle();
    expect(find.text('New balance: 28 pack'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Stock In'));
    await tester.pumpAndSettle();

    expect(controller.findById('prd-002')!.quantity, 28);
    expect(
      controller.activeStockAlerts.any((a) => a.productId == 'prd-002'),
      isFalse,
    );
    expect(find.textContaining('Stock In: +20 pack'), findsOneWidget);
  });

  testWidgets(
      'Alerts page manages automatic alerts with toggle, mark read, filter and dismiss',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: AlertsPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Automatic Low Stock Alerts'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Automatic Low Stock Alerts'), findsOneWidget);
    expect(find.text('Active alerts: 4 · Unread: 4'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await scrollCenter(tester, find.text('Mark all read'));
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(controller.unreadStockAlertCount, 0);
    expect(find.text('Active alerts: 4 · Unread: 0'), findsOneWidget);

    await scrollCenter(tester, find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(controller.lowStockAlertsEnabled, isFalse);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await scrollCenter(tester, find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(controller.lowStockAlertsEnabled, isTrue);

    final pAlert = controller.activeStockAlerts.firstWhere(
      (a) => a.productId == 'prd-005',
    );
    final pDetail = find.text(pAlert.detail);
    await scrollCenter(tester, pDetail);
    final pCard =
        find.ancestor(of: pDetail, matching: find.byType(AppCard)).first;
    final dismissBtn = find.descendant(
      of: pCard,
      matching: find.byTooltip('Dismiss alert'),
    );
    await scrollCenter(tester, dismissBtn);
    await tester.tap(dismissBtn);
    await tester.pumpAndSettle();

    expect(controller.stockAlerts.any((a) => a.productId == 'prd-005'), isFalse);
    expect(find.text(pAlert.detail), findsNothing);

    await scrollCenter(tester, find.byType(SegmentedButton<String>));
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<String>),
        matching: find.text('All Alerts (${controller.stockAlerts.length})'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.stockAlerts.length, 3);

    await controller.adjustStock(
      productId: 'prd-002',
      type: MovementType.stockOut,
      amount: 38,
      reason: 'Bulk order',
    );
    await tester.pumpAndSettle();

    await scrollCenter(tester, find.byType(SegmentedButton<String>));
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<String>),
        matching: find.text('Active'),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.activeStockAlertCount, 4);
    expect(controller.unreadStockAlertCount, 1);
    final newDetail = find.text('10 pack left · Reorder at 15 pack');
    await scrollCenter(tester, newDetail);
    expect(newDetail, findsOneWidget);
  });

  testWidgets(
      'Expiry alerts page lists expired and soon-to-expire items and manages filters, window, toggle, read and dismiss',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: AlertsPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Expiry Alerts'), findsOneWidget);
    expect(find.text('Automatic Expiry Alerts'), findsOneWidget);
    expect(find.text('Expired: 2 · Expiring soon: 2 · Unread: 4'), findsOneWidget);
    expect(
      tester.widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>)).selected,
      {true},
    );

    final expiredAlert = controller.activeExpiryAlerts.firstWhere(
      (a) => a.productId == 'prd-004',
    );
    final expiredDetail = find.text(expiredAlert.detail);
    await scrollCenter(tester, expiredDetail);
    expect(expiredDetail, findsOneWidget);

    final expiredCard = find
        .ancestor(of: expiredDetail, matching: find.byType(AppCard))
        .first;
    final editExpiryBtn = find.descendant(
      of: expiredCard,
      matching: find.text('Edit Expiry'),
    );
    await scrollCenter(tester, editExpiryBtn);
    await tester.tap(editExpiryBtn);
    await tester.pumpAndSettle();

    expect(find.byType(AddEditProductPage), findsOneWidget);
    final pastInlineWarning = find.text(
      'Expiry alert: This item is past its expiry date',
    );
    await scrollCenter(tester, pastInlineWarning);
    expect(pastInlineWarning, findsOneWidget);

    Navigator.of(tester.element(find.byType(AddEditProductPage))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(AlertsPage), findsOneWidget);

    final soonAlert = controller.activeExpiryAlerts.firstWhere(
      (a) => a.productId == 'prd-001',
    );
    final soonDetail = find.text(soonAlert.detail);
    await scrollCenter(tester, soonDetail);
    expect(soonDetail, findsOneWidget);
    expect(soonAlert.detail, 'Expires in 12 days · 60 pack on hand');

    await scrollCenter(tester, find.widgetWithText(ChoiceChip, 'Expiring Soon'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Expiring Soon'));
    await tester.pumpAndSettle();
    expect(expiredDetail, findsNothing);

    final prd002Detail = find.text('Expires in 24 days · 48 pack on hand');
    await scrollCenter(tester, prd002Detail);
    expect(prd002Detail, findsOneWidget);

    await scrollCenter(tester, find.widgetWithText(ChoiceChip, 'Expired'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Expired'));
    await tester.pumpAndSettle();
    expect(prd002Detail, findsNothing);

    await scrollCenter(tester, expiredDetail);
    expect(expiredDetail, findsOneWidget);

    await scrollCenter(tester, find.widgetWithText(ChoiceChip, '7 days'));
    await tester.tap(find.widgetWithText(ChoiceChip, '7 days'));
    await tester.pumpAndSettle();
    expect(controller.expiryWarningDays, 7);
    expect(controller.activeExpiringSoonAlertCount, 0);
    expect(controller.activeExpiredAlertCount, 2);

    final narrowSummary = find.text('Expired: 2 · Expiring soon: 0 · Unread: 2');
    await scrollCenter(tester, narrowSummary);
    expect(narrowSummary, findsOneWidget);

    await scrollCenter(tester, find.widgetWithText(ChoiceChip, '30 days'));
    await tester.tap(find.widgetWithText(ChoiceChip, '30 days'));
    await tester.pumpAndSettle();
    expect(controller.expiryWarningDays, 30);
    expect(controller.activeExpiringSoonAlertCount, 2);

    await scrollCenter(tester, find.widgetWithText(ChoiceChip, 'All'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    await scrollCenter(tester, find.text('Mark expiry read'));
    await tester.tap(find.text('Mark expiry read'));
    await tester.pumpAndSettle();
    expect(controller.unreadExpiryAlertCount, 0);
    expect(find.text('Mark expiry read'), findsNothing);

    await scrollCenter(tester, find.byType(SegmentedButton<bool>));
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<bool>),
        matching: find.text('Off'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.expiryAlertsEnabled, isFalse);

    await scrollCenter(tester, find.byType(SegmentedButton<bool>));
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<bool>),
        matching: find.text('On'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.expiryAlertsEnabled, isTrue);

    await scrollCenter(tester, expiredDetail);
    final refreshedExpiredCard = find
        .ancestor(of: expiredDetail, matching: find.byType(AppCard))
        .first;
    final dismissBtn = find.descendant(
      of: refreshedExpiredCard,
      matching: find.byTooltip('Dismiss expiry alert'),
    );
    await scrollCenter(tester, dismissBtn);
    await tester.tap(dismissBtn);
    await tester.pumpAndSettle();

    expect(controller.activeExpiryAlertCount, 3);
    expect(expiredDetail, findsNothing);

    final soonSectionHeader = find.text('Expiring Soon (2)');
    await scrollCenter(tester, soonSectionHeader);
    expect(soonSectionHeader, findsOneWidget);
    expect(find.byTooltip('Edit expiry date'), findsWidgets);
  });

  testWidgets(
      'Dashboard expiry banner drives Inventory expiry filters and detail/edit pages show expiry status',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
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

    await scrollCenter(tester, find.text('Expiry Alerts'));
    expect(find.text('Expiry Alerts'), findsOneWidget);
    expect(
      find.text('2 expired · 2 expiring within 30 days'),
      findsOneWidget,
    );
    expect(find.text('2 expiring soon'), findsOneWidget);

    final soonButton = find.widgetWithText(OutlinedButton, 'Expiring Soon (2)');
    await scrollCenter(tester, soonButton);
    await tester.tap(soonButton);
    await tester.pumpAndSettle();

    expect(controller.expiringSoonOnly, isTrue);
    expect(controller.expiredOnly, isFalse);
    expect(controller.filteredProducts.length, 2);
    expect(find.text('Expiring Soon'), findsWidgets);
    expect(find.text('Bottled Drinking Water (24 Pack)'), findsOneWidget);
    expect(find.text('Canned Food Variety Pack'), findsOneWidget);
    expect(find.text('Thermal Shipping Labels'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    await scrollCenter(tester, find.text('Expiry Alerts'));
    final expiredButton = find.widgetWithText(OutlinedButton, 'Expired (2)');
    await scrollCenter(tester, expiredButton);
    await tester.tap(expiredButton);
    await tester.pumpAndSettle();

    expect(controller.expiredOnly, isTrue);
    expect(controller.expiringSoonOnly, isFalse);
    expect(find.text('Thermal Shipping Labels'), findsOneWidget);
    expect(find.text('Bottled Drinking Water (24 Pack)'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailPage(
          controller: controller,
          productId: 'prd-001',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final expiryStatusLabel = find.text('Expiry Status');
    await scrollCenter(tester, expiryStatusLabel);
    expect(expiryStatusLabel, findsOneWidget);
    expect(find.text('Expires in 12 days'), findsOneWidget);

    final detailBanner = find.textContaining('Expiry alert: Expires in 12 days (');
    await scrollCenter(tester, detailBanner);
    expect(detailBanner, findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: AddEditProductPage(
          controller: controller,
          existingProduct: controller.findById('prd-001'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final editInline = find.text(
      'Expiry alert: Expires in 12 days (within 30-day alert window)',
    );
    await scrollCenter(tester, editInline);
    expect(editInline, findsOneWidget);
  });

  testWidgets(
      'Shell shows expiry snackbars for soon-to-expire and newly expired crossings and View Alerts opens Alerts',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeKey: true,
      AppConstants.activeUserEmailKey: 'alex@stocka.app',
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

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final created = await controller.saveProduct(
      Product(
        id: 'prd-milk-expiry',
        name: 'Fresh Milk Carton',
        sku: 'MLK-9001',
        category: 'Food',
        quantity: 50,
        reorderLevel: 10,
        unitPrice: 3.5,
        unit: 'pcs',
        expiryDate: today.add(const Duration(days: 60)),
        updatedAt: DateTime.now(),
      ),
    );
    expect(created, isNotNull);
    expect(controller.pendingExpiryAlertNotice, isNull);
    await tester.pumpAndSettle();

    await controller.saveProduct(
      created!.copyWith(expiryDate: today.add(const Duration(days: 5))),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Expiry alert: Fresh Milk Carton — Expires in 5 days · 50 pcs on hand'),
      findsOneWidget,
    );
    expect(find.text('View Alerts'), findsOneWidget);

    await tester.tap(find.text('View Alerts'));
    await tester.pumpAndSettle();

    expect(controller.activeExpiringSoonAlertCount, 3);
    expect(find.text('Automatic Expiry Alerts'), findsOneWidget);
    expect(find.text('Mark expiry read'), findsOneWidget);

    await controller.saveProduct(
      created.copyWith(expiryDate: today.subtract(const Duration(days: 1))),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Expired item alert: Fresh Milk Carton — Expired 1 day ago · 50 pcs on hand'),
      findsOneWidget,
    );
    expect(controller.activeExpiredAlertCount, 3);
    expect(controller.activeExpiringSoonAlertCount, 2);
  });

  testWidgets(
      'Notifications page filters Stocka updates and reminders and manages preferences and read state',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();
    await controller.adjustStock(
      productId: 'prd-003',
      type: MovementType.stockIn,
      amount: 5,
      reason: 'Audit top-up',
    );
    expect(controller.notifications.length, 4);

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: NotificationsPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Notifications'), findsOneWidget);
    expect(find.text('Notification Center'), findsOneWidget);

    final updatesSwitch =
        find.widgetWithText(SwitchListTile, 'Stocka Updates');
    await scrollCenter(tester, updatesSwitch);
    await tester.tap(updatesSwitch);
    await tester.pumpAndSettle();
    expect(controller.stockaUpdatesNotificationsEnabled, isFalse);
    await tester.tap(updatesSwitch);
    await tester.pumpAndSettle();
    expect(controller.stockaUpdatesNotificationsEnabled, isTrue);

    final remindersSwitch =
        find.widgetWithText(SwitchListTile, 'Expiry Reminders');
    await scrollCenter(tester, remindersSwitch);
    await tester.tap(remindersSwitch);
    await tester.pumpAndSettle();
    expect(controller.expiryRemindersEnabled, isFalse);
    await tester.tap(remindersSwitch);
    await tester.pumpAndSettle();
    expect(controller.expiryRemindersEnabled, isTrue);

    await scrollCenter(tester, find.text('3 days'));
    await tester.tap(find.text('3 days'));
    await tester.pumpAndSettle();
    expect(controller.expiryReminderLeadDays, 3);

    await scrollCenter(tester, find.text('14 days'));
    await tester.tap(find.text('14 days'));
    await tester.pumpAndSettle();
    expect(controller.expiryReminderLeadDays, 14);

    await scrollCenter(tester, find.text('Check reminders now'));
    await tester.tap(find.text('Check reminders now'));
    await tester.pumpAndSettle();
    expect(
      find.text('Expiry reminders checked - no new reminders'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    Finder segment(String label) => find.descendant(
          of: find.byType(SegmentedButton<String>),
          matching: find.text(label),
        );

    final remindersSeg = segment('Reminders');
    await scrollCenter(tester, remindersSeg);
    await tester.tap(remindersSeg);
    await tester.pumpAndSettle();
    expect(find.text('Stock In recorded'), findsNothing);
    await scrollCenter(tester, find.text('Expiry reminder'));
    expect(find.text('Expiry reminder'), findsOneWidget);

    final updatesSeg = segment('Updates');
    await scrollCenter(tester, updatesSeg);
    await tester.tap(updatesSeg);
    await tester.pumpAndSettle();
    await scrollCenter(tester, find.text('Stock In recorded'));
    expect(find.text('Stock In recorded'), findsOneWidget);

    final markReadBtn = find.text('Mark read');
    await scrollCenter(tester, markReadBtn);
    await tester.tap(markReadBtn);
    await tester.pumpAndSettle();
    expect(controller.unreadStockaUpdateCount, 0);
    expect(controller.unreadNotificationCount, 3);

    final unreadChip = find.text('Unread only');
    await scrollCenter(tester, unreadChip);
    await tester.tap(unreadChip);
    await tester.pumpAndSettle();
    expect(find.text('Stock In recorded'), findsNothing);
    expect(find.text('No unread notifications'), findsOneWidget);

    await scrollCenter(tester, unreadChip);
    await tester.tap(unreadChip);
    await tester.pumpAndSettle();
    await scrollCenter(tester, find.text('Stock In recorded'));
    expect(find.text('Stock In recorded'), findsOneWidget);

    final allSeg = segment('All');
    await scrollCenter(tester, allSeg);
    await tester.tap(allSeg);
    await tester.pumpAndSettle();

    final markAllBtn = find.text('Mark all read');
    await scrollCenter(tester, markAllBtn);
    await tester.tap(markAllBtn);
    await tester.pumpAndSettle();
    expect(controller.unreadNotificationCount, 0);

    final firstDismiss = find.byTooltip('Dismiss notification').first;
    await scrollCenter(tester, firstDismiss);
    await tester.tap(find.byTooltip('Dismiss notification').first);
    await tester.pumpAndSettle();
    expect(controller.notifications.length, 3);

    final clearAllBtn = find.text('Clear all');
    await scrollCenter(tester, clearAllBtn);
    await tester.tap(clearAllBtn);
    await tester.pumpAndSettle();
    expect(controller.notifications, isEmpty);
    expect(find.text('No notifications yet'), findsOneWidget);
  });

  testWidgets(
      'Notification cards deep-link to AddEditProductPage for reminders and ProductDetailPage for updates',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await ServiceLocator.createInventoryController();
    await controller.loadAll();
    await controller.adjustStock(
      productId: 'prd-003',
      type: MovementType.stockIn,
      amount: 5,
    );

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: NotificationsPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    final remindersSeg = find.descendant(
      of: find.byType(SegmentedButton<String>),
      matching: find.text('Reminders'),
    );
    await scrollCenter(tester, remindersSeg);
    await tester.tap(remindersSeg);
    await tester.pumpAndSettle();

    final unreadBeforeReminderTap = controller.unreadNotificationCount;
    final reviewBtns = find.widgetWithText(TextButton, 'Review Expiry');
    await scrollCenter(tester, reviewBtns.first);
    await tester.tap(find.widgetWithText(TextButton, 'Review Expiry').first);
    await tester.pumpAndSettle();
    expect(find.byType(AddEditProductPage), findsOneWidget);
    expect(controller.unreadNotificationCount, unreadBeforeReminderTap - 1);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);

    final updatesSeg = find.descendant(
      of: find.byType(SegmentedButton<String>),
      matching: find.text('Updates'),
    );
    await scrollCenter(tester, updatesSeg);
    await tester.tap(updatesSeg);
    await tester.pumpAndSettle();

    final viewBtns = find.widgetWithText(TextButton, 'View Item');
    await scrollCenter(tester, viewBtns.first);
    await tester.tap(find.widgetWithText(TextButton, 'View Item').first);
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(controller.unreadStockaUpdateCount, 0);
  });

  testWidgets(
      'Shell bells, Stock Management Stock In flow, Alerts banner and Profile link open Notification Center',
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

    expect(find.byTooltip('Open notifications'), findsOneWidget);
    await tester.tap(find.byTooltip('Open notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.text('Notification Center'), findsOneWidget);
    expect(find.byTooltip('Open alerts'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Inventory Overview'), findsOneWidget);
    expect(find.byTooltip('Open alerts'), findsOneWidget);

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryPage), findsOneWidget);
    expect(find.byTooltip('Open notifications'), findsOneWidget);

    await tester.tap(find.byTooltip('Stock management'));
    await tester.pumpAndSettle();
    expect(find.byType(StockManagementPage), findsOneWidget);
    expect(find.byTooltip('Open notifications'), findsOneWidget);

    final stockInQuickBtn =
        find.byTooltip('Stock In: Canned Food Variety Pack');
    await tester.ensureVisible(stockInQuickBtn);
    await tester.pumpAndSettle();
    await tester.tap(stockInQuickBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('+5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Purchase order'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Stock In'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(controller.stockaUpdateNotifications.length, 1);
    expect(
      controller.stockaUpdateNotifications.first.type,
      StockaNotificationType.stockIn,
    );

    await tester.tap(find.byTooltip('Open notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
    await scrollCenter(tester, find.text('Stock In recorded'));
    expect(find.text('Stock In recorded'), findsOneWidget);
    expect(
      find.textContaining('Canned Food Variety Pack: +5 pack'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(StockManagementPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(InventoryPage), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsPage), findsOneWidget);
    expect(find.byTooltip('Open notifications'), findsOneWidget);

    final alertBannerLink =
        find.text('Stocka updates and expiry reminders');
    await scrollCenter(tester, alertBannerLink);
    await tester.tap(alertBannerLink);
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AlertsPage), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    final profileLink = find.text('Notifications');
    await scrollCenter(tester, profileLink);
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
  });
}
