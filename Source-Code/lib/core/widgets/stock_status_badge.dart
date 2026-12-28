import 'package:material_ui/material_ui.dart';

import '../../features/inventory/domain/entities/product.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Semantic pill badge showing whether a SKU is in stock, low, or depleted.
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final StockStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (fg, bg) = switch (status) {
      StockStatus.inStock => isDark
          ? (AppColors.inStockDark, AppColors.inStockBgDark)
          : (AppColors.inStock, AppColors.inStockBg),
      StockStatus.lowStock => isDark
          ? (AppColors.lowStockDark, AppColors.lowStockBgDark)
          : (AppColors.lowStock, AppColors.lowStockBg),
      StockStatus.outOfStock => isDark
          ? (AppColors.outOfStockDark, AppColors.outOfStockBgDark)
          : (AppColors.outOfStock, AppColors.outOfStockBg),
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
        status.label,
        style: TextStyle(
          color: fg,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
