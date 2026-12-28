import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../domain/entities/product.dart';

/// Polished rounded SKU card with soft blue icon squircle, Hero animation, and quick adjust.
class ProductListTile extends StatelessWidget {
  const ProductListTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onQuickAdjust,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onQuickAdjust;

  static IconData iconForCategory(String category) => switch (category) {
        'Electronics' => Icons.devices_other_rounded,
        'Accessories' => Icons.headphones_rounded,
        'Packaging' => Icons.inventory_2_rounded,
        'Stationery' => Icons.article_rounded,
        'Hardware' => Icons.handyman_rounded,
        'Apparel' => Icons.checkroom_rounded,
        _ => Icons.category_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconBg =
        isDark ? theme.colorScheme.primaryContainer : AppColors.softBlueWash;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spaceLg - 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Hero(
            tag: 'sku-icon-${product.id}',
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd + 2),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                ),
              ),
              child: Icon(
                iconForCategory(product.category),
                color: theme.colorScheme.primary,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${product.sku} · ${product.category}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.spaceSm - 2),
                Wrap(
                  spacing: AppConstants.spaceSm,
                  runSpacing: AppConstants.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StockStatusBadge(
                      status: product.status,
                      compact: true,
                      expired: product.isExpired,
                    ),
                    Text(
                      CurrencyFormatter.format(product.unitPrice),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spaceSm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.quantity}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                product.unit,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppConstants.spaceXs),
              IconButton.filledTonal(
                tooltip: 'Adjust stock',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: iconBg,
                  foregroundColor: theme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onQuickAdjust,
                icon: const Icon(Icons.swap_vert_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
