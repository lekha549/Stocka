import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/app/di/service_locator.dart';
import 'package:stocka/core/constants/app_constants.dart';
import 'package:stocka/core/constants/category_catalog.dart';
import 'package:stocka/core/error/failures.dart';
import 'package:stocka/core/utils/currency_formatter.dart';
import 'package:stocka/core/utils/validators.dart';
import 'package:stocka/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:stocka/features/inventory/data/models/product_model.dart';
import 'package:stocka/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stocka/features/inventory/domain/entities/product.dart';
import 'package:stocka/features/inventory/domain/entities/stock_alert.dart';
import 'package:stocka/features/inventory/domain/entities/stock_movement.dart';
import 'package:stocka/features/inventory/domain/usecases/get_inventory_summary.dart';

void main() {
  group('Product entity & summary', () {
    test('computes StockStatus and totalValue accurately', () {
      final now = DateTime(2026, 12, 28);
      final inStock = Product(
        id: '1',
        name: 'Item A',
        sku: 'SKU-A',
        category: 'Electronics',
        quantity: 20,
        reorderLevel: 5,
        unitPrice: 12.5,
        unit: 'pcs',
        updatedAt: now,
      );
      final lowStock = inStock.copyWith(id: '2', quantity: 5);
      final outStock = inStock.copyWith(id: '3', quantity: 0);

      expect(inStock.status, StockStatus.inStock);
      expect(inStock.totalValue, 250.0);
      expect(lowStock.status, StockStatus.lowStock);
      expect(outStock.status, StockStatus.outOfStock);

      final summary = const GetInventorySummary()([inStock, lowStock, outStock]);
      expect(summary.totalSkus, 3);
      expect(summary.totalUnits, 25);
      expect(summary.availableItems, 2);
      expect(summary.lowStockCount, 1);
      expect(summary.outOfStockCount, 1);
      expect(summary.expiredCount, 0);
      expect(summary.alertCount, 2);
      expect(summary.categoryCounts['Electronics'], 3);
    });

    test('flags expired products and excludes them from available items', () {
      final now = DateTime(2026, 12, 28);
      final fresh = Product(
        id: '1',
        name: 'Fresh Item',
        sku: 'SKU-F',
        category: 'Packaging',
        quantity: 10,
        reorderLevel: 5,
        unitPrice: 2.0,
        unit: 'pcs',
        expiryDate: now.add(const Duration(days: 30)),
        updatedAt: now,
      );
      final expired = fresh.copyWith(
        id: '2',
        name: 'Expired Item',
        sku: 'SKU-E',
        expiryDate: now.subtract(const Duration(days: 2)),
      );
      final noExpiry = fresh.copyWith(id: '3', expiryDate: null);

      expect(fresh.isExpired, isFalse);
      expect(fresh.isAvailable, isTrue);
      expect(expired.isExpired, isTrue);
      expect(expired.isAvailable, isFalse);
      expect(noExpiry.isExpired, isFalse);

      final summary = const GetInventorySummary()([fresh, expired, noExpiry]);
      expect(summary.totalSkus, 3);
      expect(summary.availableItems, 2);
      expect(summary.expiredCount, 1);
      expect(summary.alertCount, 1);
    });

    test('persists an attached product image path through JSON and copyWith', () {
      final now = DateTime(2026, 12, 28);
      final product = Product(
        id: 'img-1',
        name: 'Camera Module',
        sku: 'CAM-01',
        category: 'Electronics',
        quantity: 12,
        reorderLevel: 4,
        unitPrice: 49.99,
        unit: 'pcs',
        location: 'Aisle B · Bin 2',
        imagePath: 'C:\\photos\\camera.png',
        updatedAt: now,
      );

      final model = ProductModel.fromEntity(product);
      final restored = ProductModel.fromJson(model.toJson());
      expect(restored.imagePath, 'C:\\photos\\camera.png');
      expect(restored.location, 'Aisle B · Bin 2');
      expect(product.copyWith().imagePath, 'C:\\photos\\camera.png');
      expect(product.copyWith(clearImagePath: true).imagePath, isNull);
    });

    test('CategoryCatalog exposes 7 image-based categories and normalizes legacy names', () {
      expect(CategoryCatalog.items, hasLength(7));
      for (final category in CategoryCatalog.items) {
        expect(category.imageAsset, startsWith('assets/images/categories/'));
        expect(category.imageAsset, endsWith('.jpg'));
        expect(CategoryCatalog.byName(category.name), same(category));
      }
      expect(CategoryCatalog.normalize('Electronics'), 'Equipment');
      expect(CategoryCatalog.normalize('apparel'), 'Clothing');
      expect(CategoryCatalog.normalize('firstaid'), 'First Aid');
      expect(CategoryCatalog.normalize('Stationery'), 'Others');
    });
  });

  group('InventoryRepositoryImpl', () {
    late InventoryRepositoryImpl repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repo = InventoryRepositoryImpl(
        SharedPrefsInventoryLocalDataSource(prefs),
      );
    });

    test('seeds demo data and adjusts stock with movement audit trail', () async {
      final products = await repo.getProducts();
      expect(products, isNotEmpty);

      final target = products.firstWhere((p) => p.quantity > 5);
      final initialQty = target.quantity;

      final afterIn = await repo.adjustStock(
        productId: target.id,
        type: MovementType.stockIn,
        amount: 4,
        reason: 'Test restock',
      );
      expect(afterIn.quantity, initialQty + 4);

      final afterOut = await repo.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 2,
        reason: 'Test dispatch',
      );
      expect(afterOut.quantity, initialQty + 2);

      final movements = await repo.getMovements();
      expect(movements.first.reason, 'Test dispatch');
      expect(movements.first.type, MovementType.stockOut);
    });

    test('prevents stock out below zero', () async {
      final products = await repo.getProducts();
      final target = products.first;
      expect(
        () => repo.adjustStock(
          productId: target.id,
          type: MovementType.stockOut,
          amount: target.quantity + 100,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('saves and deletes a product cleanly', () async {
      final created = await repo.saveProduct(
        Product(
          id: 'custom-1',
          name: 'Thermal Printer',
          sku: 'PRT-900',
          category: 'Hardware',
          quantity: 7,
          reorderLevel: 3,
          unitPrice: 120.0,
          unit: 'pcs',
          updatedAt: DateTime(2026, 12, 28),
        ),
      );
      expect(created.name, 'Thermal Printer');

      var all = await repo.getProducts();
      expect(all.any((p) => p.id == 'custom-1'), isTrue);

      await repo.deleteProduct('custom-1');
      all = await repo.getProducts();
      expect(all.any((p) => p.id == 'custom-1'), isFalse);
    });

    test('edits product details, logs quantity changes and blocks duplicate SKU',
        () async {
      final products = await repo.getProducts();
      final target = products.firstWhere((p) => p.quantity > 5);
      final other = products.firstWhere((p) => p.id != target.id);

      final updated = await repo.saveProduct(
        target.copyWith(
          name: 'Updated Food Crate',
          quantity: target.quantity + 6,
          location: 'Aisle D · Bin 9',
          unitPrice: 19.5,
        ),
      );

      expect(updated.name, 'Updated Food Crate');
      expect(updated.quantity, target.quantity + 6);
      expect(updated.location, 'Aisle D · Bin 9');
      expect(updated.unitPrice, 19.5);
      expect(updated.id, target.id);

      final persisted = await repo.getProducts();
      final stored = persisted.firstWhere((p) => p.id == target.id);
      expect(stored.name, 'Updated Food Crate');
      expect(stored.quantity, target.quantity + 6);

      final movements = await repo.getMovements();
      expect(movements.first.productId, target.id);
      expect(movements.first.quantityChanged, 6);
      expect(movements.first.reason, 'Updated product count');

      await expectLater(
        repo.saveProduct(target.copyWith(sku: other.sku)),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('deletes a product and keeps remaining items persisted', () async {
      final before = await repo.getProducts();
      final target = before.first;
      final remainingCount = before.length - 1;

      await repo.deleteProduct(target.id);
      final after = await repo.getProducts();

      expect(after.length, remainingCount);
      expect(after.any((p) => p.id == target.id), isFalse);

      repo = InventoryRepositoryImpl(
        SharedPrefsInventoryLocalDataSource(
          await SharedPreferences.getInstance(),
        ),
      );
      final reloaded = await repo.getProducts();
      expect(reloaded.any((p) => p.id == target.id), isFalse);
    });
  });

  group('Stock management & transaction history', () {
    test('stock in and stock out update balances and record transaction history',
        () async {
      SharedPreferences.setMockInitialValues({});
      final controller = await ServiceLocator.createInventoryController();
      await controller.loadAll();

      final target = controller.products.firstWhere(
        (p) => p.name == 'Canned Food Variety Pack',
      );
      final initialQty = target.quantity;
      final initialMovCount = controller.movements.length;
      final initialTargetMovements =
          controller.movementsForProduct(target.id).length;
      final initialInUnits = controller.stockInUnits;
      final initialOutUnits = controller.stockOutUnits;

      final inError = await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockIn,
        amount: 12,
        reason: 'Purchase order #77',
      );
      expect(inError, isNull);
      expect(controller.findById(target.id)!.quantity, initialQty + 12);
      expect(controller.movements.length, initialMovCount + 1);
      final inMovement = controller.movements.first;
      expect(inMovement.type, MovementType.stockIn);
      expect(inMovement.quantityChanged, 12);
      expect(inMovement.previousQuantity, initialQty);
      expect(inMovement.newQuantity, initialQty + 12);
      expect(inMovement.reason, 'Purchase order #77');
      expect(controller.stockInUnits, initialInUnits + 12);

      final outError = await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 20,
        reason: 'Customer order #9',
      );
      expect(outError, isNull);
      expect(controller.findById(target.id)!.quantity, initialQty - 8);
      final outMovement = controller.movements.first;
      expect(outMovement.type, MovementType.stockOut);
      expect(outMovement.quantityChanged, 20);
      expect(outMovement.previousQuantity, initialQty + 12);
      expect(outMovement.newQuantity, initialQty - 8);
      expect(outMovement.reason, 'Customer order #9');
      expect(controller.stockOutUnits, initialOutUnits + 20);

      final invalidError = await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 500,
        reason: 'Oversell',
      );
      expect(invalidError, isNotNull);
      expect(controller.findById(target.id)!.quantity, initialQty - 8);
      expect(controller.movements.length, initialMovCount + 2);

      await controller.loadAll();
      expect(controller.findById(target.id)!.quantity, initialQty - 8);
      expect(controller.movements.length, initialMovCount + 2);
      expect(
        controller.movementsForProduct(target.id).length,
        initialTargetMovements + 2,
      );
    });

    test('transaction history filters by type and multi-token search and resets',
        () async {
      SharedPreferences.setMockInitialValues({});
      final controller = await ServiceLocator.createInventoryController();
      await controller.loadAll();

      expect(controller.filteredMovements.length, controller.movements.length);
      expect(controller.hasActiveMovementFilters, isFalse);

      controller.setMovementFilter(MovementType.stockIn);
      expect(controller.hasActiveMovementFilters, isTrue);
      expect(controller.filteredMovements, isNotEmpty);
      expect(
        controller.filteredMovements.every(
          (m) => m.type == MovementType.stockIn,
        ),
        isTrue,
      );

      controller.setMovementSearchQuery('water PO');
      expect(controller.filteredMovements.length, 1);
      expect(
        controller.filteredMovements.single.productName,
        'Bottled Drinking Water (24 Pack)',
      );

      controller.setMovementSearchQuery('no-such-transaction');
      expect(controller.filteredMovements, isEmpty);

      controller.clearMovementFilters();
      expect(controller.movementFilter, isNull);
      expect(controller.movementSearchQuery, isEmpty);
      expect(controller.hasActiveMovementFilters, isFalse);
      expect(controller.filteredMovements.length, controller.movements.length);
    });
  });

  group('Automatic low stock alerts', () {
    test('trigger automatically on threshold crossing, escalate, persist and resolve',
        () async {
      SharedPreferences.setMockInitialValues({});
      final controller = await ServiceLocator.createInventoryController();
      await controller.loadAll();

      final initialActive = controller.activeStockAlertCount;
      final initialUnread = controller.unreadStockAlertCount;
      expect(initialActive, 4);
      expect(initialUnread, 4);
      expect(controller.lowStockAlertsEnabled, isTrue);
      expect(controller.pendingAlertNotice, isNull);

      final target = controller.products.firstWhere(
        (p) => p.name == 'Canned Food Variety Pack',
      );

      final out1 = await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 33,
        reason: 'Bulk order #1',
      );
      expect(out1, isNull);
      expect(controller.findById(target.id)!.quantity, 15);
      expect(controller.findById(target.id)!.status, StockStatus.lowStock);
      expect(controller.activeStockAlertCount, initialActive + 1);
      expect(controller.unreadStockAlertCount, initialUnread + 1);

      final notice = controller.pendingAlertNotice;
      expect(notice, isNotNull);
      expect(notice!.productId, target.id);
      expect(notice.type, StockAlertType.lowStock);
      expect(notice.quantity, 15);
      expect(notice.reorderLevel, 15);
      expect(notice.headline, 'Low stock alert');
      expect(notice.detail, contains('15 pack left'));
      expect(controller.activeStockAlerts.first.productId, target.id);

      final consumed = controller.consumePendingAlertNotice();
      expect(consumed?.id, notice.id);
      expect(controller.pendingAlertNotice, isNull);

      await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 5,
        reason: 'Further sale',
      );
      expect(controller.activeStockAlertCount, initialActive + 1);
      expect(controller.pendingAlertNotice, isNull);
      expect(
        controller
            .activeStockAlerts
            .firstWhere((a) => a.productId == target.id)
            .quantity,
        10,
      );

      await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 10,
        reason: 'Cleared remaining stock',
      );
      expect(controller.activeStockAlertCount, initialActive + 1);
      final outNotice = controller.pendingAlertNotice;
      expect(outNotice, isNotNull);
      expect(outNotice!.type, StockAlertType.outOfStock);
      expect(outNotice.quantity, 0);
      expect(outNotice.headline, 'Out of stock alert');

      final restarted = await ServiceLocator.createInventoryController();
      await restarted.loadAll();
      expect(restarted.activeStockAlertCount, initialActive + 1);
      expect(
        restarted
            .activeStockAlerts
            .firstWhere((a) => a.productId == target.id)
            .type,
        StockAlertType.outOfStock,
      );

      await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockIn,
        amount: 25,
        reason: 'Replenishment',
      );
      expect(controller.activeStockAlertCount, initialActive);
      expect(controller.pendingAlertNotice, isNull);
      expect(
        controller.activeStockAlerts.any((a) => a.productId == target.id),
        isFalse,
      );

      await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 16,
        reason: 'Second wave orders',
      );
      expect(controller.activeStockAlertCount, initialActive + 1);
      expect(controller.pendingAlertNotice, isNotNull);
      final records = controller.stockAlertsForProduct(target.id);
      expect(records.length, 2);
      expect(records.where((a) => a.isResolved).length, 1);
      expect(records.where((a) => !a.isResolved).length, 1);

      final roundTrip = StockAlert.fromJson(notice.toJson());
      expect(roundTrip.id, notice.id);
      expect(roundTrip.productId, notice.productId);
      expect(roundTrip.type, notice.type);
      expect(roundTrip.quantity, notice.quantity);
      expect(roundTrip.reorderLevel, notice.reorderLevel);
      expect(roundTrip.createdAt, notice.createdAt);
    });

    test('toggle, mark read, dismiss and delete cleanup manage alerts correctly',
        () async {
      SharedPreferences.setMockInitialValues({});
      final controller = await ServiceLocator.createInventoryController();
      await controller.loadAll();

      final target = controller.products.firstWhere(
        (p) => p.name == 'Canned Food Variety Pack',
      );

      await controller.setLowStockAlertsEnabled(false);
      expect(controller.lowStockAlertsEnabled, isFalse);
      final disabledPrefs = await SharedPreferences.getInstance();
      expect(
        disabledPrefs.getBool(AppConstants.lowStockAlertsEnabledKey),
        isFalse,
      );

      await controller.adjustStock(
        productId: target.id,
        type: MovementType.stockOut,
        amount: 40,
        reason: 'Sale while muted',
      );
      expect(controller.findById(target.id)!.quantity, 8);
      expect(controller.pendingAlertNotice, isNull);
      expect(
        controller.activeStockAlerts.any((a) => a.productId == target.id),
        isFalse,
      );

      await controller.setLowStockAlertsEnabled(true);
      expect(controller.lowStockAlertsEnabled, isTrue);

      final paracetamol = controller.products.firstWhere(
        (p) => p.name == 'Paracetamol 500mg Tablets',
      );
      final pAlert = controller.activeStockAlerts.firstWhere(
        (a) => a.productId == paracetamol.id,
      );
      await controller.markStockAlertRead(pAlert.id);
      expect(controller.unreadStockAlertCount, controller.activeStockAlertCount - 1);

      await controller.markAllStockAlertsRead();
      expect(controller.unreadStockAlertCount, 0);

      await controller.dismissStockAlert(pAlert.id);
      expect(controller.stockAlerts.any((a) => a.id == pAlert.id), isFalse);
      await controller.loadAll();
      expect(controller.stockAlerts.any((a) => a.id == pAlert.id), isFalse);

      await controller.clearResolvedStockAlerts();
      expect(controller.stockAlerts.every((a) => !a.isResolved), isTrue);

      final created = await controller.saveProduct(
        Product(
          id: 'prd-low-test',
          name: 'Emergency Low Stock Item',
          sku: 'LOW-9999',
          category: 'Others',
          quantity: 2,
          reorderLevel: 10,
          unitPrice: 5,
          unit: 'pcs',
          updatedAt: DateTime.now(),
        ),
      );
      expect(created, isNotNull);
      expect(controller.pendingAlertNotice, isNotNull);
      expect(controller.pendingAlertNotice!.productId, created!.id);
      expect(
        controller.activeStockAlerts.any((a) => a.productId == created.id),
        isTrue,
      );

      final deleted = await controller.deleteProduct(created.id);
      expect(deleted, isTrue);
      expect(controller.stockAlertsForProduct(created.id), isEmpty);
    });
  });

  group('Formatters & Validators', () {
    test('formats currency properly', () {
      expect(CurrencyFormatter.format(1234.5), r'$1,234.50');
      expect(CurrencyFormatter.compact(1500), r'$1.5k');
      expect(CurrencyFormatter.compact(2500000), r'$2.5M');
    });

    test('validates inventory input fields', () {
      expect(Validators.requiredText(''), isNotNull);
      expect(Validators.requiredText('SKU-1'), isNull);
      expect(Validators.nonNegativeInt('-1'), isNotNull);
      expect(Validators.nonNegativeInt('0'), isNull);
      expect(Validators.positiveInt('0'), isNotNull);
      expect(Validators.positiveInt('3'), isNull);
      expect(Validators.nonNegativeDouble('abc'), isNotNull);
      expect(Validators.nonNegativeDouble('9.99'), isNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('bad-email'), isNotNull);
      expect(Validators.email('alex@stocka.app'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);
      expect(Validators.phone(''), isNotNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('+91 98765 43210'), isNull);
    });
  });
}
