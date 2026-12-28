import '../../../../core/constants/app_constants.dart';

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
    this.expiryDate,
    this.imagePath,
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
  final DateTime? expiryDate;
  final String? imagePath;
  final DateTime updatedAt;

  double get totalValue => quantity * unitPrice;

  bool get isExpired {
    if (expiryDate == null) return false;
    final expiry = expiryDate!;
    final today = DateTime.now();
    return DateTime(expiry.year, expiry.month, expiry.day)
        .isBefore(DateTime(today.year, today.month, today.day));
  }

  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    final expiry = expiryDate!;
    final today = DateTime.now();
    return DateTime(expiry.year, expiry.month, expiry.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
  }

  bool isExpiringWithinDays(int days) {
    final remaining = daysUntilExpiry;
    return remaining != null && remaining >= 0 && remaining <= days;
  }

  bool get isExpiringSoon =>
      isExpiringWithinDays(AppConstants.expiryWarningDays);

  String get expiryStatusLabel {
    final remaining = daysUntilExpiry;
    if (expiryDate == null || remaining == null) return 'No expiry date';
    if (isExpired) {
      return remaining == -1
          ? 'Expired 1 day ago'
          : 'Expired ${-remaining} days ago';
    }
    if (remaining == 0) return 'Expires today';
    if (remaining == 1) return 'Expires in 1 day';
    return 'Expires in $remaining days';
  }

  bool get isAvailable => quantity > 0 && !isExpired;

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
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? imagePath,
    bool clearImagePath = false,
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
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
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
    required this.availableItems,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.expiredCount,
    this.expiringSoonCount = 0,
    required this.categoryCounts,
  });

  final int totalSkus;
  final int totalUnits;
  final double totalValue;
  final int availableItems;
  final int lowStockCount;
  final int outOfStockCount;
  final int expiredCount;
  final int expiringSoonCount;
  final Map<String, int> categoryCounts;

  int get alertCount => lowStockCount + outOfStockCount + expiredCount;
}
