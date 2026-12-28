import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/product_list_tile.dart';
import '../widgets/stock_adjustment_sheet.dart';
import '../widgets/stock_movement_tile.dart';
import 'add_edit_product_page.dart';

/// Detailed product view featuring banner imagery, Hero icon badge, and quick adjustments.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.productId,
    required this.controller,
  });

  final String productId;
  final InventoryController controller;

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Remove "$name" from your inventory list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await controller.deleteProduct(productId);
    if (ok && context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "$name"')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final product = controller.findById(productId);
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product')),
            body: const Center(child: Text('This product no longer exists.')),
          );
        }

        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final pad = ResponsiveLayout.horizontalPadding(context);
        final history = controller.movements
            .where((m) => m.productId == product.id)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(product.sku),
            actions: [
              IconButton(
                tooltip: 'Edit product',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddEditProductPage(
                      controller: controller,
                      existingProduct: product,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete product',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _confirmDelete(context, product.name),
              ),
              const SizedBox(width: AppConstants.spaceXs),
            ],
          ),
          body: ResponsiveContentFrame(
            maxWidth: 880,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                pad,
                AppConstants.spaceSm,
                pad,
                AppConstants.space2xl,
              ),
              children: [
                AnimatedEntrance(
                  child: ScreenHeroBanner(
                    assetPath: AppConstants.inventoryBannerAsset,
                    eyebrow: product.category.toUpperCase(),
                    icon: ProductListTile.iconForCategory(product.category),
                    title: product.name,
                    subtitle: 'SKU ${product.sku} · ${product.location.isNotEmpty ? product.location : 'Unassigned bin'}',
                    height: 152,
                    lightOverlay: true,
                    trailing: Hero(
                      tag: 'sku-icon-${product.id}',
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: isDark
                              ? theme.colorScheme.primaryContainer
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.lightShadow,
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          ProductListTile.iconForCategory(product.category),
                          color: theme.colorScheme.primary,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                AnimatedEntrance(
                  delayMs: 80,
                  child: AppCard(
                    padding: const EdgeInsets.all(AppConstants.spaceXl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Stock Summary',
                              style: theme.textTheme.titleMedium,
                            ),
                            const Spacer(),
                            StockStatusBadge(
                              status: product.status,
                              expired: product.isExpired,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceLg),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricColumn(
                                label: 'On Hand',
                                value: '${product.quantity} ${product.unit}',
                              ),
                            ),
                            Expanded(
                              child: _MetricColumn(
                                label: 'Unit Price',
                                value: CurrencyFormatter.format(
                                  product.unitPrice,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _MetricColumn(
                                label: 'Total Value',
                                value: CurrencyFormatter.format(
                                  product.totalValue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceXl),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => StockAdjustmentSheet.show(
                                  context: context,
                                  product: product,
                                  controller: controller,
                                  initialType: MovementType.stockIn,
                                ),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Stock In'),
                              ),
                            ),
                            const SizedBox(width: AppConstants.spaceMd),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: product.quantity <= 0
                                    ? null
                                    : () => StockAdjustmentSheet.show(
                                          context: context,
                                          product: product,
                                          controller: controller,
                                          initialType: MovementType.stockOut,
                                        ),
                                icon: const Icon(Icons.remove_rounded),
                                label: const Text('Stock Out'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                AnimatedEntrance(
                  delayMs: 140,
                  child: AppCard(
                    child: Column(
                      children: [
                        _DetailRow(label: 'SKU', value: product.sku),
                        const Divider(height: AppConstants.spaceXl),
                        _DetailRow(
                          label: 'Reorder Level',
                          value: '${product.reorderLevel} ${product.unit}',
                        ),
                        if (product.supplier.isNotEmpty) ...[
                          const Divider(height: AppConstants.spaceXl),
                          _DetailRow(
                            label: 'Supplier',
                            value: product.supplier,
                          ),
                        ],
                        if (product.location.isNotEmpty) ...[
                          const Divider(height: AppConstants.spaceXl),
                          _DetailRow(
                            label: 'Location',
                            value: product.location,
                          ),
                        ],
                        if (product.expiryDate != null) ...[
                          const Divider(height: AppConstants.spaceXl),
                          _DetailRow(
                            label: 'Expiry Date',
                            value: DateFormatter.shortDate(product.expiryDate!),
                          ),
                        ],
                        const Divider(height: AppConstants.spaceXl),
                        _DetailRow(
                          label: 'Last Updated',
                          value: DateFormatter.dateTime(product.updatedAt),
                        ),
                        if (product.notes.isNotEmpty) ...[
                          const Divider(height: AppConstants.spaceXl),
                          _DetailRow(label: 'Notes', value: product.notes),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXl),
                SectionHeader(title: 'SKU Activity (${history.length})'),
                const SizedBox(height: AppConstants.spaceSm),
                if (history.isEmpty)
                  AppCard(
                    child: Text(
                      'No adjustments recorded for this item yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...history.map(
                    (m) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppConstants.spaceSm),
                      child: StockMovementTile(movement: m),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
