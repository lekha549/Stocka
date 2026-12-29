import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_local_datasource.dart';
import '../models/product_model.dart';
import '../models/stock_movement_model.dart';

/// Concrete [InventoryRepository] backed by an [InventoryLocalDataSource].
class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._localDataSource);

  final InventoryLocalDataSource _localDataSource;

  @override
  Future<List<Product>> getProducts() async {
    await _localDataSource.ensureSeeded();
    final items = await _localDataSource.readProducts();
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  @override
  Future<List<StockMovement>> getMovements() async {
    await _localDataSource.ensureSeeded();
    final items = await _localDataSource.readMovements();
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  @override
  Future<Product> saveProduct(Product product) async {
    await _localDataSource.ensureSeeded();
    final products = await _localDataSource.readProducts();
    final now = DateTime.now();
    final normalized = ProductModel.fromEntity(product.copyWith(updatedAt: now));

    if (normalized.name.trim().isEmpty) {
      throw const ValidationFailure('Product name is required.');
    }
    if (normalized.sku.trim().isEmpty) {
      throw const ValidationFailure('SKU is required.');
    }
    if (normalized.quantity < 0) {
      throw const ValidationFailure('Quantity cannot be negative.');
    }
    if (normalized.reorderLevel < 0) {
      throw const ValidationFailure('Reorder level cannot be negative.');
    }
    if (normalized.unitPrice < 0) {
      throw const ValidationFailure('Unit price cannot be negative.');
    }

    final duplicateSku = products.any(
      (p) =>
          p.id != normalized.id &&
          p.sku.toUpperCase() == normalized.sku.toUpperCase(),
    );
    if (duplicateSku) {
      throw ValidationFailure(
        'SKU "${normalized.sku}" is already used by another item.',
      );
    }

    final existingIndex = products.indexWhere((p) => p.id == normalized.id);
    if (existingIndex >= 0) {
      final previous = products[existingIndex];
      products[existingIndex] = normalized;
      await _localDataSource.writeProducts(products);

      if (previous.quantity != normalized.quantity) {
        final diff = normalized.quantity - previous.quantity;
        await _appendMovement(
          StockMovementModel(
            id: _newId('mov'),
            productId: normalized.id,
            productName: normalized.name,
            productSku: normalized.sku,
            type: diff >= 0 ? MovementType.stockIn : MovementType.stockOut,
            quantityChanged: diff.abs(),
            previousQuantity: previous.quantity,
            newQuantity: normalized.quantity,
            reason: 'Updated product count',
            timestamp: now,
          ),
        );
      }
      return normalized;
    }

    products.insert(0, normalized);
    await _localDataSource.writeProducts(products);
    if (normalized.quantity > 0) {
      await _appendMovement(
        StockMovementModel(
          id: _newId('mov'),
          productId: normalized.id,
          productName: normalized.name,
          productSku: normalized.sku,
          type: MovementType.stockIn,
          quantityChanged: normalized.quantity,
          previousQuantity: 0,
          newQuantity: normalized.quantity,
          reason: 'Initial stock added',
          timestamp: now,
        ),
      );
    }
    return normalized;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _localDataSource.ensureSeeded();
    final products = await _localDataSource.readProducts();
    products.removeWhere((p) => p.id == productId);
    await _localDataSource.writeProducts(products);
  }

  @override
  Future<Product> adjustStock({
    required String productId,
    required MovementType type,
    required int amount,
    String reason = '',
  }) async {
    if (amount <= 0) {
      throw const ValidationFailure('Adjustment amount must be greater than 0.');
    }

    await _localDataSource.ensureSeeded();
    final products = await _localDataSource.readProducts();
    final index = products.indexWhere((p) => p.id == productId);
    if (index < 0) {
      throw const NotFoundFailure('Product not found.');
    }

    final current = products[index];
    final nextQty = type == MovementType.stockIn
        ? current.quantity + amount
        : current.quantity - amount;

    if (nextQty < 0) {
      throw ValidationFailure(
        'Cannot remove $amount ${current.unit}. Only ${current.quantity} available.',
      );
    }

    final now = DateTime.now();
    final updated = ProductModel.fromEntity(
      current.copyWith(quantity: nextQty, updatedAt: now),
    );
    products[index] = updated;
    await _localDataSource.writeProducts(products);

    await _appendMovement(
      StockMovementModel(
        id: _newId('mov'),
        productId: updated.id,
        productName: updated.name,
        productSku: updated.sku,
        type: type,
        quantityChanged: amount,
        previousQuantity: current.quantity,
        newQuantity: nextQty,
        reason: reason.trim().isEmpty ? type.label : reason.trim(),
        timestamp: now,
      ),
    );

    return updated;
  }

  @override
  Future<void> resetDemoData() => _localDataSource.resetSeedData();

  @override
  Future<void> clearAllData() => _localDataSource.clearAll();

  Future<void> _appendMovement(StockMovementModel movement) async {
    final movements = await _localDataSource.readMovements();
    movements.insert(0, movement);
    if (movements.length > 200) {
      movements.removeRange(200, movements.length);
    }
    await _localDataSource.writeMovements(movements);
  }

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}
