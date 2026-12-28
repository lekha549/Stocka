import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/repositories/auth_local_repository.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/inventory/data/datasources/inventory_local_datasource.dart';
import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/domain/usecases/adjust_stock.dart';
import '../../features/inventory/domain/usecases/delete_product.dart';
import '../../features/inventory/domain/usecases/get_inventory_summary.dart';
import '../../features/inventory/domain/usecases/get_movements.dart';
import '../../features/inventory/domain/usecases/get_products.dart';
import '../../features/inventory/domain/usecases/save_product.dart';
import '../../features/inventory/presentation/controllers/inventory_controller.dart';

/// Lightweight manual dependency injector wiring Clean Architecture layers.
class ServiceLocator {
  const ServiceLocator._();

  static Future<InventoryController> createInventoryController({
    SharedPreferences? sharedPreferences,
  }) async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    final localDataSource = SharedPrefsInventoryLocalDataSource(prefs);
    final repository = InventoryRepositoryImpl(localDataSource);

    return InventoryController(
      repository: repository,
      prefs: prefs,
      getProducts: GetProducts(repository),
      getMovements: GetMovements(repository),
      saveProduct: SaveProduct(repository),
      deleteProduct: DeleteProduct(repository),
      adjustStock: AdjustStock(repository),
      getSummary: const GetInventorySummary(),
    );
  }

  static Future<AuthController> createAuthController({
    SharedPreferences? sharedPreferences,
  }) async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    return AuthController(AuthLocalRepository(prefs));
  }
}
