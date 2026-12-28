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
          name: 'USB-C Fast Charger 65W',
          sku: 'ELC-1042',
          category: 'Electronics',
          quantity: 48,
          reorderLevel: 15,
          unitPrice: 24.50,
          unit: 'pcs',
          supplier: 'VoltEdge Supply',
          location: 'Aisle A · Bin 3',
          notes: 'GaN compact adapter, dual port.',
          expiryDate: now.add(const Duration(days: 365)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        ProductModel(
          id: 'prd-002',
          name: 'Corrugated Mailer Box (M)',
          sku: 'PKG-2081',
          category: 'Packaging',
          quantity: 12,
          reorderLevel: 30,
          unitPrice: 1.40,
          unit: 'pcs',
          supplier: 'CraftBox Co.',
          location: 'Rack C · Shelf 1',
          notes: 'Reorder triggered below 30 units.',
          expiryDate: now.add(const Duration(days: 90)),
          updatedAt: now.subtract(const Duration(hours: 5)),
        ),
        ProductModel(
          id: 'prd-003',
          name: 'Wireless Barcode Scanner',
          sku: 'ELC-1180',
          category: 'Electronics',
          quantity: 0,
          reorderLevel: 5,
          unitPrice: 68.00,
          unit: 'pcs',
          supplier: 'ScanPro Systems',
          location: 'Aisle A · Bin 8',
          notes: '2.4GHz + Bluetooth, awaiting restock.',
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        ProductModel(
          id: 'prd-004',
          name: 'Thermal Shipping Labels',
          sku: 'PKG-2114',
          category: 'Packaging',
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
          name: 'Aluminum Laptop Stand',
          sku: 'ACC-3019',
          category: 'Accessories',
          quantity: 19,
          reorderLevel: 8,
          unitPrice: 34.90,
          unit: 'pcs',
          supplier: 'ErgoDesk Imports',
          location: 'Aisle B · Bin 2',
          notes: 'Foldable anodized silver finish.',
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        ProductModel(
          id: 'prd-006',
          name: 'A4 Recycled Copier Paper',
          sku: 'STN-4005',
          category: 'Stationery',
          quantity: 6,
          reorderLevel: 10,
          unitPrice: 6.20,
          unit: 'pack',
          supplier: 'GreenSheet Office',
          location: 'Cabinet D · Low',
          notes: '80gsm, 500 sheets per ream.',
          expiryDate: now.add(const Duration(days: 180)),
          updatedAt: now.subtract(const Duration(days: 3)),
        ),
        ProductModel(
          id: 'prd-007',
          name: 'Heavy-Duty Packing Tape',
          sku: 'HRD-5092',
          category: 'Hardware',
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
          name: 'Braided USB-C Cable (2m)',
          sku: 'ACC-3074',
          category: 'Accessories',
          quantity: 9,
          reorderLevel: 12,
          unitPrice: 8.50,
          unit: 'pcs',
          supplier: 'VoltEdge Supply',
          location: 'Aisle B · Bin 5',
          notes: '100W PD rated nylon weave.',
          updatedAt: now.subtract(const Duration(days: 5)),
        ),
      ];

  List<StockMovementModel> _buildSeedMovements(DateTime now) => [
        StockMovementModel(
          id: 'mov-001',
          productId: 'prd-001',
          productName: 'USB-C Fast Charger 65W',
          productSku: 'ELC-1042',
          type: MovementType.stockIn,
          quantityChanged: 20,
          previousQuantity: 28,
          newQuantity: 48,
          reason: 'PO #2026-41 received',
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
        StockMovementModel(
          id: 'mov-002',
          productId: 'prd-002',
          productName: 'Corrugated Mailer Box (M)',
          productSku: 'PKG-2081',
          type: MovementType.stockOut,
          quantityChanged: 18,
          previousQuantity: 30,
          newQuantity: 12,
          reason: 'Order fulfillment batch #18',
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
