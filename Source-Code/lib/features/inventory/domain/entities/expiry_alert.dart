/// Type of automatic expiry alert generated from product expiry dates.
enum ExpiryAlertType {
  expired,
  expiringSoon;

  String get label => switch (this) {
        ExpiryAlertType.expired => 'Expired',
        ExpiryAlertType.expiringSoon => 'Expiring Soon',
      };

  String get headline => switch (this) {
        ExpiryAlertType.expired => 'Expired item alert',
        ExpiryAlertType.expiringSoon => 'Expiry alert',
      };
}

/// Persisted automatic alert raised when an item is expired or soon-to-expire.
class ExpiryAlert {
  const ExpiryAlert({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.type,
    required this.quantity,
    required this.unit,
    required this.expiryDate,
    required this.daysRemaining,
    required this.windowDays,
    required this.createdAt,
    this.isRead = false,
    this.isResolved = false,
    this.isDismissed = false,
  });

  final String id;
  final String productId;
  final String productName;
  final String productSku;
  final ExpiryAlertType type;
  final int quantity;
  final String unit;
  final DateTime expiryDate;
  final int daysRemaining;
  final int windowDays;
  final DateTime createdAt;
  final bool isRead;
  final bool isResolved;
  final bool isDismissed;

  String get headline => type.headline;

  String get detail {
    if (type == ExpiryAlertType.expired) {
      final when = daysRemaining < 0
          ? (daysRemaining == -1
              ? 'Expired 1 day ago'
              : 'Expired ${-daysRemaining} days ago')
          : 'Expired today';
      return '$when · $quantity $unit on hand';
    }
    final when = daysRemaining <= 0
        ? 'Expires today'
        : daysRemaining == 1
            ? 'Expires in 1 day'
            : 'Expires in $daysRemaining days';
    return '$when · $quantity $unit on hand';
  }

  ExpiryAlert copyWith({
    String? id,
    String? productId,
    String? productName,
    String? productSku,
    ExpiryAlertType? type,
    int? quantity,
    String? unit,
    DateTime? expiryDate,
    int? daysRemaining,
    int? windowDays,
    DateTime? createdAt,
    bool? isRead,
    bool? isResolved,
    bool? isDismissed,
  }) {
    return ExpiryAlert(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productSku: productSku ?? this.productSku,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      daysRemaining: daysRemaining ?? this.daysRemaining,
      windowDays: windowDays ?? this.windowDays,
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
        'unit': unit,
        'expiryDate': expiryDate.toIso8601String(),
        'daysRemaining': daysRemaining,
        'windowDays': windowDays,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'isResolved': isResolved,
        'isDismissed': isDismissed,
      };

  factory ExpiryAlert.fromJson(Map<String, dynamic> json) {
    return ExpiryAlert(
      id: json['id'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      productSku: json['productSku'] as String? ?? '',
      type: ExpiryAlertType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => ExpiryAlertType.expiringSoon,
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String? ?? 'pcs',
      expiryDate: DateTime.tryParse(json['expiryDate'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      daysRemaining: (json['daysRemaining'] as num?)?.toInt() ?? 0,
      windowDays:
          (json['windowDays'] as num?)?.toInt() ?? 30,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isRead: json['isRead'] as bool? ?? false,
      isResolved: json['isResolved'] as bool? ?? false,
      isDismissed: json['isDismissed'] as bool? ?? false,
    );
  }
}
