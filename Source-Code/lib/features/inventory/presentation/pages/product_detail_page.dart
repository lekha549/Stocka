import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/stock_adjustment_sheet.dart';
import '../widgets/stock_movement_tile.dart';
import 'add_edit_product_page.dart';

/// Detailed product view with quick Stock In / Out actions and SKU history.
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
                AppCard(
                  padding: const EdgeInsets.all(AppConstants.spaceXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.category,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.name,
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StockStatusBadge(status: product.status),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceXl),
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
                              value:
                                  CurrencyFormatter.format(product.unitPrice),
                            ),
                          ),
                          Expanded(
                            child: _MetricColumn(
                              label: 'Total Value',
                              value:
                                  CurrencyFormatter.format(product.totalValue),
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
                const SizedBox(height: AppConstants.spaceLg),
                AppCard(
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
                        _DetailRow(label: 'Supplier', value: product.supplier),
                      ],
                      if (product.location.isNotEmpty) ...[
                        const Divider(height: AppConstants.spaceXl),
                        _DetailRow(label: 'Location', value: product.location),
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
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
