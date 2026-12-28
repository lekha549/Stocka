import '../repositories/inventory_repository.dart';

class DeleteProduct {
  const DeleteProduct(this._repository);
  final InventoryRepository _repository;

  Future<void> call(String productId) => _repository.deleteProduct(productId);
}
