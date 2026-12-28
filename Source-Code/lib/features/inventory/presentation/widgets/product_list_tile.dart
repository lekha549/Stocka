import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../domain/entities/product.dart';

/// Reusable inventory row/card displaying SKU metadata, health, and quick adjust.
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

  IconData _categoryIcon(String category) => switch (category) {
        'Electronics' => Icons.memory_rounded,
        'Accessories' => Icons.headphones_rounded,
        'Packaging' => Icons.inventory_2_rounded,
        'Stationery' => Icons.description_rounded,
        'Hardware' => Icons.construction_rounded,
        'Apparel' => Icons.checkroom_rounded,
        _ => Icons.category_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spaceLg - 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Icon(
              _categoryIcon(product.category),
              color: theme.colorScheme.primary,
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
                    StockStatusBadge(status: product.status, compact: true),
                    Text(
                      CurrencyFormatter.format(product.unitPrice),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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
