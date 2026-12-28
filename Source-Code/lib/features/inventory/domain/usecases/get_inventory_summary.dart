import '../../../../core/constants/app_constants.dart';
import '../entities/product.dart';

/// Pure domain calculation that derives KPI metrics from a product list.
class GetInventorySummary {
  const GetInventorySummary();

  InventorySummary call(
    List<Product> products, {
    int expiryWarningDays = AppConstants.expiryWarningDays,
  }) {
    var totalUnits = 0;
    var totalValue = 0.0;
    var availableItems = 0;
    var lowStockCount = 0;
    var outOfStockCount = 0;
    var expiredCount = 0;
    var expiringSoonCount = 0;
    final categoryCounts = <String, int>{};

    for (final product in products) {
      totalUnits += product.quantity;
      totalValue += product.totalValue;
      if (product.isAvailable) availableItems++;
      if (product.isExpired) expiredCount++;
      if (product.isExpiringWithinDays(expiryWarningDays)) {
        expiringSoonCount++;
      }
      categoryCounts[product.category] =
          (categoryCounts[product.category] ?? 0) + 1;

      switch (product.status) {
        case StockStatus.outOfStock:
          outOfStockCount++;
        case StockStatus.lowStock:
          lowStockCount++;
        case StockStatus.inStock:
          break;
      }
    }

    return InventorySummary(
      totalSkus: products.length,
      totalUnits: totalUnits,
      totalValue: totalValue,
      availableItems: availableItems,
      lowStockCount: lowStockCount,
      outOfStockCount: outOfStockCount,
      expiredCount: expiredCount,
      expiringSoonCount: expiringSoonCount,
      categoryCounts: categoryCounts,
    );
  }
}
