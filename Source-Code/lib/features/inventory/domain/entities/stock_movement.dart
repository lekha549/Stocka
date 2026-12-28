/// Direction of a stock quantity change.
enum MovementType {
  stockIn,
  stockOut;

  String get label => switch (this) {
        MovementType.stockIn => 'Stock In',
        MovementType.stockOut => 'Stock Out',
      };
}

/// Audit record of an inventory quantity adjustment.
class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.type,
    required this.quantityChanged,
    required this.previousQuantity,
    required this.newQuantity,
    this.reason = '',
    required this.timestamp,
  });

  final String id;
  final String productId;
  final String productName;
  final String productSku;
  final MovementType type;
  final int quantityChanged;
  final int previousQuantity;
  final int newQuantity;
  final String reason;
  final DateTime timestamp;
}
