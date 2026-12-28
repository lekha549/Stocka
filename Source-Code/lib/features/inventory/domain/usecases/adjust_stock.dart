import '../entities/product.dart';
import '../entities/stock_movement.dart';
import '../repositories/inventory_repository.dart';

class AdjustStock {
  const AdjustStock(this._repository);
  final InventoryRepository _repository;

  Future<Product> call({
    required String productId,
    required MovementType type,
    required int amount,
    String reason = '',
  }) {
    return _repository.adjustStock(
      productId: productId,
      type: type,
      amount: amount,
      reason: reason,
    );
  }
}
