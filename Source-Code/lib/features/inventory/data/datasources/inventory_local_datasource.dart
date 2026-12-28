import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/stock_movement.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';

/// Offline-first local data source backed by [SharedPreferences].
abstract interface class InventoryLocalDataSource {
  Future<List<ProductModel>> readProducts();
  Future<void> writeProducts(List<ProductModel> products);
  Future<List<StockMovementModel>> readMovements();
  Future<void> writeMovements(List<StockMovementModel> movements);
  Future<void> ensureSeeded();
  Future<void> resetSeedData();
  Future<void> clearAll();
}

class SharedPrefsInventoryLocalDataSource implements InventoryLocalDataSource {
  SharedPrefsInventoryLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> ensureSeeded() async {
    final alreadySeeded = _prefs.getBool(AppConstants.seededStorageKey) ?? false;
    if (!alreadySeeded) {
      await resetSeedData();
    }
  }

  @override
  Future<void> resetSeedData() async {
    final now = DateTime.now();
    final seedProducts = _buildSeedProducts(now);
    final seedMovements = _buildSeedMovements(now);
    await writeProducts(seedProducts);
    await writeMovements(seedMovements);
    await _prefs.setBool(AppConstants.seededStorageKey, true);
  }

  @override
  Future<void> clearAll() async {
    await writeProducts([]);
    await writeMovements([]);
    await _prefs.setBool(AppConstants.seededStorageKey, true);
  }

  @override
  Future<List<ProductModel>> readProducts() async {
    final raw = _prefs.getString(AppConstants.productsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> writeProducts(List<ProductModel> products) async {
    final payload = jsonEncode(products.map((p) => p.toJson()).toList());
    await _prefs.setString(AppConstants.productsStorageKey, payload);
  }

  @override
  Future<List<StockMovementModel>> readMovements() async {
    final raw = _prefs.getString(AppConstants.movementsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => StockMovementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> writeMovements(List<StockMovementModel> movements) async {
    final payload = jsonEncode(movements.map((m) => m.toJson()).toList());
    await _prefs.setString(AppConstants.movementsStorageKey, payload);
  }

  List<ProductModel> _buildSeedProducts(DateTime now) => [
        ProductModel(
          id: 'prd-001',
          name: 'Bottled Drinking Water (24 Pack)',
          sku: 'WTR-1001',
          category: 'Water',
          quantity: 60,
          reorderLevel: 15,
          unitPrice: 18.00,
          unit: 'pack',
          supplier: 'AquaPure Water Co.',
          location: 'Aisle A · Bay 1',
          notes: '500ml bottles, 24 per shrink wrap.',
          expiryDate: now.add(const Duration(days: 240)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        ProductModel(
          id: 'prd-002',
          name: 'Canned Food Variety Pack',
          sku: 'FOD-2004',
          category: 'Food',
          quantity: 48,
          reorderLevel: 15,
          unitPrice: 32.50,
          unit: 'pack',
          supplier: 'Harvest Foods',
          location: 'Aisle B · Shelf 2',
          notes: 'Assorted canned vegetables and beans.',
          expiryDate: now.add(const Duration(days: 365)),
          updatedAt: now.subtract(const Duration(hours: 5)),
        ),
        ProductModel(
          id: 'prd-003',
          name: 'Wireless Barcode Scanner',
          sku: 'ELC-1180',
          category: 'Equipment',
          quantity: 0,
          reorderLevel: 5,
          unitPrice: 68.00,
          unit: 'pcs',
          supplier: 'ScanPro Systems',
          location: 'Aisle E · Bin 8',
          notes: '2.4GHz + Bluetooth, awaiting restock.',
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        ProductModel(
          id: 'prd-004',
          name: 'Thermal Shipping Labels',
          sku: 'PKG-2114',
          category: 'Others',
          quantity: 26,
          reorderLevel: 10,
          unitPrice: 9.75,
          unit: 'pack',
          supplier: 'CraftBox Co.',
          location: 'Rack C · Shelf 4',
          notes: '4×6 inch direct thermal, 500 labels per pack.',
          expiryDate: now.subtract(const Duration(days: 14)),
          updatedAt: now.subtract(const Duration(days: 1, hours: 6)),
        ),
        ProductModel(
          id: 'prd-005',
          name: 'Paracetamol 500mg Tablets',
          sku: 'MED-3019',
          category: 'Medicine',
          quantity: 6,
          reorderLevel: 10,
          unitPrice: 6.20,
          unit: 'box',
          supplier: 'MediCore Labs',
          location: 'Cabinet M · Shelf 1',
          notes: '20 tablets per blister pack.',
          expiryDate: now.add(const Duration(days: 180)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        ProductModel(
          id: 'prd-006',
          name: 'First Aid Kit (Standard)',
          sku: 'FST-4005',
          category: 'First Aid',
          quantity: 8,
          reorderLevel: 12,
          unitPrice: 24.90,
          unit: 'set',
          supplier: 'SafeLife Medical',
          location: 'Cabinet M · Shelf 3',
          notes: 'Bandages, antiseptic wipes, gloves and scissors.',
          expiryDate: now.add(const Duration(days: 365)),
          updatedAt: now.subtract(const Duration(days: 3)),
        ),
        ProductModel(
          id: 'prd-007',
          name: 'Heavy-Duty Packing Tape',
          sku: 'HRD-5092',
          category: 'Others',
          quantity: 74,
          reorderLevel: 20,
          unitPrice: 3.10,
          unit: 'pcs',
          supplier: 'SecureSeal Ltd.',
          location: 'Rack C · Shelf 2',
          notes: '48mm clear acrylic adhesive.',
          expiryDate: now.subtract(const Duration(days: 6)),
          updatedAt: now.subtract(const Duration(days: 4)),
        ),
        ProductModel(
          id: 'prd-008',
          name: 'Cotton Winter Jacket',
          sku: 'CLT-3074',
          category: 'Clothing',
          quantity: 9,
          reorderLevel: 12,
          unitPrice: 34.50,
          unit: 'pcs',
          supplier: 'WarmWear Co.',
          location: 'Rack F · Shelf 2',
          notes: 'Unisex insulated jacket, assorted sizes.',
          updatedAt: now.subtract(const Duration(days: 5)),
        ),
      ];

  List<StockMovementModel> _buildSeedMovements(DateTime now) => [
        StockMovementModel(
          id: 'mov-001',
          productId: 'prd-001',
          productName: 'Bottled Drinking Water (24 Pack)',
          productSku: 'WTR-1001',
          type: MovementType.stockIn,
          quantityChanged: 24,
          previousQuantity: 36,
          newQuantity: 60,
          reason: 'PO #2026-41 received',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
        StockMovementModel(
          id: 'mov-002',
          productId: 'prd-002',
          productName: 'Canned Food Variety Pack',
          productSku: 'FOD-2004',
          type: MovementType.stockOut,
          quantityChanged: 12,
          previousQuantity: 60,
          newQuantity: 48,
          reason: 'Distribution batch #18',
          timestamp: now.subtract(const Duration(hours: 5)),
        ),
        StockMovementModel(
          id: 'mov-003',
          productId: 'prd-003',
          productName: 'Wireless Barcode Scanner',
          productSku: 'ELC-1180',
          type: MovementType.stockOut,
          quantityChanged: 4,
          previousQuantity: 4,
          newQuantity: 0,
          reason: 'Warehouse station rollout',
          timestamp: now.subtract(const Duration(days: 1)),
        ),
        StockMovementModel(
          id: 'mov-004',
          productId: 'prd-004',
          productName: 'Thermal Shipping Labels',
          productSku: 'PKG-2114',
          type: MovementType.stockIn,
          quantityChanged: 15,
          previousQuantity: 11,
          newQuantity: 26,
          reason: 'Monthly restock',
          timestamp: now.subtract(const Duration(days: 1, hours: 6)),
        ),
      ];
}
