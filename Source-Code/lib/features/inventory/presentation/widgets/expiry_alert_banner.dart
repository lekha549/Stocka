import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/expiry_alert.dart';

void showExpiryAlertSnackBar({
  required ScaffoldMessengerState messenger,
  required ExpiryAlert alert,
  VoidCallback? onViewAlerts,
}) {
  final isExpired = alert.type == ExpiryAlertType.expired;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isExpired ? AppColors.expired : AppColors.lowStock,
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            Icon(
              isExpired
                  ? Icons.event_busy_rounded
                  : Icons.hourglass_top_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${alert.headline}: ${alert.productName} — ${alert.detail}',
                style: const TextStyle(color: Colors.white),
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
