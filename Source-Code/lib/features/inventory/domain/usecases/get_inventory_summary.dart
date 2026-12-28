import '../entities/product.dart';

/// Pure domain calculation that derives KPI metrics from a product list.
class GetInventorySummary {
  const GetInventorySummary();

  InventorySummary call(List<Product> products) {
    var totalUnits = 0;
    var totalValue = 0.0;
    var lowStockCount = 0;
    var outOfStockCount = 0;
    final categoryCounts = <String, int>{};

    for (final product in products) {
      totalUnits += product.quantity;
      totalValue += product.totalValue;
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
      lowStockCount: lowStockCount,
      outOfStockCount: outOfStockCount,
      categoryCounts: categoryCounts,
    );
  }
}
