import '../entities/product.dart';
import '../repositories/inventory_repository.dart';

class SaveProduct {
  const SaveProduct(this._repository);
  final InventoryRepository _repository;

  Future<Product> call(Product product) => _repository.saveProduct(product);
}
