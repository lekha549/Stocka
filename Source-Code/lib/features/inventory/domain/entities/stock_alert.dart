/// Type of automatic stock-level alert generated from product quantity thresholds.
enum StockAlertType {
  lowStock,
  outOfStock;

  String get label => switch (this) {
        StockAlertType.lowStock => 'Low Stock',
        StockAlertType.outOfStock => 'Out of Stock',
      };

  String get headline => switch (this) {
        StockAlertType.lowStock => 'Low stock alert',
        StockAlertType.outOfStock => 'Out of stock alert',
      };
}

/// Persisted automatic alert raised when an item's quantity crosses its reorder level.
class StockAlert {
  const StockAlert({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.type,
    required this.quantity,
    required this.reorderLevel,
    required this.unit,
    required this.createdAt,
    this.isRead = false,
    this.isResolved = false,
    this.isDismissed = false,
  });

  final String id;
  final String productId;
  final String productName;
  final String productSku;
  final StockAlertType type;
  final int quantity;
  final int reorderLevel;
  final String unit;
  final DateTime createdAt;
  final bool isRead;
  final bool isResolved;
  final bool isDismissed;

  String get headline => type.headline;

  String get detail =>
      '$quantity $unit left · Reorder at $reorderLevel $unit';

  StockAlert copyWith({
    String? id,
    String? productId,
    String? productName,
    String? productSku,
    StockAlertType? type,
    int? quantity,
    int? reorderLevel,
    String? unit,
    DateTime? createdAt,
    bool? isRead,
    bool? isResolved,
    bool? isDismissed,
  }) {
    return StockAlert(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productSku: productSku ?? this.productSku,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      isResolved: isResolved ?? this.isResolved,
      isDismissed: isDismissed ?? this.isDismissed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'productSku': productSku,
        'type': type.name,
        'quantity': quantity,
        'reorderLevel': reorderLevel,
        'unit': unit,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'isResolved': isResolved,
        'isDismissed': isDismissed,
      };

  factory StockAlert.fromJson(Map<String, dynamic> json) {
    return StockAlert(
      id: json['id'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      productSku: json['productSku'] as String? ?? '',
      type: StockAlertType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => StockAlertType.lowStock,
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      reorderLevel: (json['reorderLevel'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String? ?? 'pcs',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
      isRead: json['isRead'] as bool? ?? false,
      isResolved: json['isResolved'] as bool? ?? false,
      isDismissed: json['isDismissed'] as bool? ?? false,
    );
  }
}
