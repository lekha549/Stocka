import 'package:material_ui/material_ui.dart';

import '../../features/inventory/domain/entities/product.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Semantic pill badge showing whether a SKU is in stock, low, depleted, or expired.
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
    this.expired = false,
  });

  final StockStatus status;
  final bool compact;
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, fg, bg) = expired
        ? isDark
            ? ('Expired', AppColors.expiredDark, AppColors.expiredBgDark)
            : ('Expired', AppColors.expired, AppColors.expiredBg)
        : switch (status) {
            StockStatus.inStock => isDark
                ? (StockStatus.inStock.label, AppColors.inStockDark,
                    AppColors.inStockBgDark)
                : (StockStatus.inStock.label, AppColors.inStock,
                    AppColors.inStockBg),
            StockStatus.lowStock => isDark
                ? (StockStatus.lowStock.label, AppColors.lowStockDark,
                    AppColors.lowStockBgDark)
                : (StockStatus.lowStock.label, AppColors.lowStock,
                    AppColors.lowStockBg),
            StockStatus.outOfStock => isDark
                ? (StockStatus.outOfStock.label, AppColors.outOfStockDark,
                    AppColors.outOfStockBgDark)
                : (StockStatus.outOfStock.label, AppColors.outOfStock,
                    AppColors.outOfStockBg),
          };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppConstants.spaceSm : AppConstants.spaceMd - 2,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
