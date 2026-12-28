import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import 'product_image.dart';

class DeleteProductDialog extends StatelessWidget {
  const DeleteProductDialog({
    super.key,
    required this.product,
  });

  final Product product;

  static Future<bool> show(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteProductDialog(product: product),
    );
    return confirmed ?? false;
  }

  static Future<bool> confirmAndDelete(
    BuildContext context,
    InventoryController controller,
    Product product,
  ) async {
    final confirmed = await show(context, product);
    if (!confirmed || !context.mounted) return false;

    final ok = await controller.deleteProduct(product.id);
    if (!context.mounted) return ok;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Deleted "${product.name}"'
              : (controller.errorMessage ?? 'Could not delete item.'),
        ),
      ),
    );
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      icon: Icon(
        Icons.delete_forever_rounded,
        color: theme.colorScheme.error,
        size: 32,
      ),
      title: const Text('Delete item?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spaceSm),
            decoration: BoxDecoration(
              color: isDark
                  ? theme.colorScheme.surfaceContainerHighest
                  : theme.colorScheme.surfaceContainerLow,
              borderRadius:
                  BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Row(
              children: [
                ProductImage(product: product, size: 44, hero: false),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'SKU ${product.sku}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Text(
            'This will permanently remove this item from your inventory. This action cannot be undone.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppConstants.spaceLg,
        0,
        AppConstants.spaceLg,
        AppConstants.spaceLg,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            minimumSize: const Size(88, 44),
          ),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
            minimumSize: const Size(110, 44),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('Delete'),
        ),
      ],
    );
  }
}
