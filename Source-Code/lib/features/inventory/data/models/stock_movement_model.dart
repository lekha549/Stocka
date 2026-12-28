import '../../domain/entities/stock_movement.dart';

/// JSON-serializable data model mapping to [StockMovement].
class StockMovementModel extends StockMovement {
  const StockMovementModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.productSku,
    required super.type,
    required super.quantityChanged,
    required super.previousQuantity,
    required super.newQuantity,
    super.reason,
    required super.timestamp,
  });

  factory StockMovementModel.fromEntity(StockMovement movement) {
    return StockMovementModel(
      id: movement.id,
      productId: movement.productId,
      productName: movement.productName,
      productSku: movement.productSku,
      type: movement.type,
      quantityChanged: movement.quantityChanged,
      previousQuantity: movement.previousQuantity,
      newQuantity: movement.newQuantity,
      reason: movement.reason,
      timestamp: movement.timestamp,
    );
  }

  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String;
    final movementType = typeName == MovementType.stockOut.name
        ? MovementType.stockOut
        : MovementType.stockIn;

    return StockMovementModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productSku: json['productSku'] as String,
      type: movementType,
      quantityChanged: (json['quantityChanged'] as num).toInt(),
      previousQuantity: (json['previousQuantity'] as num).toInt(),
      newQuantity: (json['newQuantity'] as num).toInt(),
      reason: (json['reason'] as String?) ?? '',
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'productSku': productSku,
      'type': type.name,
      'quantityChanged': quantityChanged,
      'previousQuantity': previousQuantity,
      'newQuantity': newQuantity,
      'reason': reason,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
