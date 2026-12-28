/// Stock health classification derived from current quantity vs reorder point.
enum StockStatus {
  inStock,
  lowStock,
  outOfStock;

  String get label => switch (this) {
        StockStatus.inStock => 'In Stock',
        StockStatus.lowStock => 'Low Stock',
        StockStatus.outOfStock => 'Out of Stock',
      };
}

/// Core domain entity representing an inventory SKU in Stocka.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.quantity,
    required this.reorderLevel,
    required this.unitPrice,
    required this.unit,
    this.supplier = '',
    this.location = '',
    this.notes = '',
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final int quantity;
  final int reorderLevel;
  final double unitPrice;
  final String unit;
  final String supplier;
  final String location;
  final String notes;
  final DateTime updatedAt;

  double get totalValue => quantity * unitPrice;

  StockStatus get status {
    if (quantity <= 0) return StockStatus.outOfStock;
    if (quantity <= reorderLevel) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  Product copyWith({
    String? id,
    String? name,
    String? sku,
    String? category,
    int? quantity,
    int? reorderLevel,
    double? unitPrice,
    String? unit,
    String? supplier,
    String? location,
    String? notes,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
      supplier: supplier ?? this.supplier,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Aggregated dashboard metrics calculated from the inventory list.
class InventorySummary {
  const InventorySummary({
    required this.totalSkus,
    required this.totalUnits,
    required this.totalValue,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.categoryCounts,
  });

  final int totalSkus;
  final int totalUnits;
  final double totalValue;
  final int lowStockCount;
  final int outOfStockCount;
  final Map<String, int> categoryCounts;

  int get alertCount => lowStockCount + outOfStockCount;
}
