import '../entities/stock_movement.dart';
import '../repositories/inventory_repository.dart';

class GetMovements {
  const GetMovements(this._repository);
  final InventoryRepository _repository;

  Future<List<StockMovement>> call() => _repository.getMovements();
}
