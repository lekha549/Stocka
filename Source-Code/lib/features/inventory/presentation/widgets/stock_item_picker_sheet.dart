import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import 'product_image.dart';
import 'stock_adjustment_sheet.dart';

Future<void> showQuickStockAdjustment({
  required BuildContext context,
  required InventoryController controller,
  required MovementType type,
}) async {
  final picked = await StockItemPickerSheet.show(
    context: context,
    controller: controller,
    type: type,
  );
  if (picked == null || !context.mounted) return;
  final product = controller.findById(picked.id) ?? picked;
  await StockAdjustmentSheet.showAndNotify(
    context: context,
    product: product,
    controller: controller,
    initialType: type,
  );
}

/// Searchable bottom sheet to pick an item before recording Stock In or Stock Out.
class StockItemPickerSheet extends StatefulWidget {
  const StockItemPickerSheet({
    super.key,
    required this.controller,
    required this.type,
  });

  final InventoryController controller;
  final MovementType type;

  static Future<Product?> show({
    required BuildContext context,
    required InventoryController controller,
    required MovementType type,
  }) {
    return showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StockItemPickerSheet(
        controller: controller,
        type: type,
      ),
    );
  }

  @override
  State<StockItemPickerSheet> createState() => _StockItemPickerSheetState();
}

class _StockItemPickerSheetState extends State<StockItemPickerSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _matches {
    final isOut = widget.type == MovementType.stockOut;
    final tokens = _searchController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final items = widget.controller.products.where((product) {
      final haystack =
          '${product.name} ${product.sku} ${product.category}'.toLowerCase();
      return tokens.every(haystack.contains);
    }).toList();
    if (isOut) {
      items.sort((a, b) {
        final aEmpty = a.quantity <= 0 ? 1 : 0;
        final bEmpty = b.quantity <= 0 ? 1 : 0;
        return aEmpty.compareTo(bEmpty);
      });
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIn = widget.type == MovementType.stockIn;
    final matches = _matches;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceXl,
            AppConstants.spaceLg,
            AppConstants.spaceXl,
            AppConstants.spaceMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isIn ? 'Select item for Stock In' : 'Select item for Stock Out',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close picker',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              AppSearchBar(
                controller: _searchController,
                hintText: 'Search item name, SKU or category...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Expanded(
                child: matches.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: 'No matching items',
                        message: 'Try another item name or SKU.',
                      )
                    : ListView.separated(
                        itemCount: matches.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppConstants.spaceSm),
                        itemBuilder: (context, index) {
                          final product = matches[index];
                          final outOfStock =
                              !isIn && product.quantity <= 0;
                          return AppCard(
                            onTap: outOfStock
                                ? null
                                : () => Navigator.of(context).pop(product),
                            padding: const EdgeInsets.all(
                              AppConstants.spaceMd,
                            ),
                            child: Row(
                              children: [
                                ProductImage(
                                  product: product,
                                  size: 44,
                                  hero: false,
                                ),
                                const SizedBox(width: AppConstants.spaceMd),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        outOfStock
                                            ? 'Out of stock · ${product.sku}'
                                            : '${product.quantity} ${product.unit} on hand · ${product.sku}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: outOfStock
                                              ? theme.colorScheme.error
                                              : theme.colorScheme
                                                  .onSurfaceVariant,
                                          fontWeight: outOfStock
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppConstants.spaceSm),
                                Icon(
                                  isIn
                                      ? Icons.add_circle_outline_rounded
                                      : Icons.remove_circle_outline_rounded,
                                  color: outOfStock
                                      ? theme.disabledColor
                                      : isIn
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.error,
                                  size: 22,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
