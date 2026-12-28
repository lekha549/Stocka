/// Notification channel grouping for the in-app Notification Center.
enum StockaNotificationCategory {
  stockaUpdate,
  expiryReminder;

  String get label => switch (this) {
        StockaNotificationCategory.stockaUpdate => 'Stocka Update',
        StockaNotificationCategory.expiryReminder => 'Expiry Reminder',
      };

  String get pluralLabel => switch (this) {
        StockaNotificationCategory.stockaUpdate => 'Stocka Updates',
        StockaNotificationCategory.expiryReminder => 'Expiry Reminders',
      };
}

/// Type of notification recorded in the Notification Center.
enum StockaNotificationType {
  productAdded,
  productUpdated,
  productDeleted,
  stockIn,
  stockOut,
  lowStock,
  expiryReminder,
  expiresToday,
  itemExpired;

  StockaNotificationCategory get category => switch (this) {
        StockaNotificationType.expiryReminder ||
        StockaNotificationType.expiresToday ||
        StockaNotificationType.itemExpired =>
          StockaNotificationCategory.expiryReminder,
        _ => StockaNotificationCategory.stockaUpdate,
      };

  String get label => switch (this) {
        StockaNotificationType.productAdded => 'Item Added',
        StockaNotificationType.productUpdated => 'Item Updated',
        StockaNotificationType.productDeleted => 'Item Deleted',
        StockaNotificationType.stockIn => 'Stock In',
        StockaNotificationType.stockOut => 'Stock Out',
        StockaNotificationType.lowStock => 'Low Stock',
        StockaNotificationType.expiryReminder => 'Expiry Reminder',
        StockaNotificationType.expiresToday => 'Expires Today',
        StockaNotificationType.itemExpired => 'Expired',
      };
}

/// Persisted Notification Center entry for Stocka updates and expiry reminders.
class StockaNotification {
  const StockaNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.productId,
    this.dedupeKey,
    this.isRead = false,
  });

  final String id;
  final StockaNotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? productId;
  final String? dedupeKey;
  final bool isRead;

  StockaNotificationCategory get category => type.category;

  StockaNotification copyWith({
    String? id,
    StockaNotificationType? type,
    String? title,
    String? body,
    DateTime? createdAt,
    String? productId,
    String? dedupeKey,
    bool? isRead,
  }) {
    return StockaNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      productId: productId ?? this.productId,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'productId': productId,
        'dedupeKey': dedupeKey,
        'isRead': isRead,
      };

  factory StockaNotification.fromJson(Map<String, dynamic> json) {
    return StockaNotification(
      id: json['id'] as String? ?? '',
      type: StockaNotificationType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => StockaNotificationType.productUpdated,
      ),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      productId: json['productId'] as String?,
      dedupeKey: json['dedupeKey'] as String?,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
