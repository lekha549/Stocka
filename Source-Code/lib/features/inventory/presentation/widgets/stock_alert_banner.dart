import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/stock_alert.dart';

/// Shows an immediate automatic low/out-of-stock warning banner above current content.
void showLowStockAlertSnackBar({
  required ScaffoldMessengerState messenger,
  required StockAlert alert,
  VoidCallback? onViewAlerts,
}) {
  final isOut = alert.type == StockAlertType.outOfStock;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isOut ? AppColors.outOfStock : AppColors.lowStock,
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${alert.headline}: ${alert.productName} — ${alert.detail}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        action: onViewAlerts == null
            ? null
            : SnackBarAction(
                label: 'View Alerts',
                textColor: Colors.white,
                onPressed: onViewAlerts,
              ),
      ),
    );
}
