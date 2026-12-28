import '../../domain/entities/product.dart';

/// JSON-serializable data model mapping to [Product].
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.sku,
    required super.category,
    required super.quantity,
    required super.reorderLevel,
    required super.unitPrice,
    required super.unit,
    super.supplier,
    super.location,
    super.notes,
    super.expiryDate,
    super.imagePath,
    required super.updatedAt,
  });

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      sku: product.sku,
      category: product.category,
      quantity: product.quantity,
      reorderLevel: product.reorderLevel,
      unitPrice: product.unitPrice,
      unit: product.unit,
      supplier: product.supplier,
      location: product.location,
      notes: product.notes,
      expiryDate: product.expiryDate,
      imagePath: product.imagePath,
      updatedAt: product.updatedAt,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawExpiry = json['expiryDate'] as String?;
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      sku: json['sku'] as String,
      category: json['category'] as String,
      quantity: (json['quantity'] as num).toInt(),
      reorderLevel: (json['reorderLevel'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      unit: (json['unit'] as String?) ?? 'pcs',
      supplier: (json['supplier'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
      expiryDate:
          (rawExpiry == null || rawExpiry.isEmpty) ? null : DateTime.parse(rawExpiry),
      imagePath: json['imagePath'] as String?,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'category': category,
      'quantity': quantity,
      'reorderLevel': reorderLevel,
      'unitPrice': unitPrice,
      'unit': unit,
      'supplier': supplier,
      'location': location,
      'notes': notes,
      'expiryDate': expiryDate?.toIso8601String(),
      'imagePath': imagePath,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
