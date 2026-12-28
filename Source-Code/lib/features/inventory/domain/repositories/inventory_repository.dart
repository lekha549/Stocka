import '../entities/product.dart';
import '../entities/stock_movement.dart';

/// Contract for inventory persistence and stock operations.
abstract interface class InventoryRepository {
  Future<List<Product>> getProducts();

  Future<List<StockMovement>> getMovements();

  Future<Product> saveProduct(Product product);

  Future<void> deleteProduct(String productId);

  Future<Product> adjustStock({
    required String productId,
    required MovementType type,
    required int amount,
    String reason = '',
  });

  Future<void> resetDemoData();

  Future<void> clearAllData();
}
