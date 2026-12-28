import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/product_list_tile.dart';
import '../widgets/stock_adjustment_sheet.dart';
import 'add_edit_product_page.dart';
import 'product_detail_page.dart';

/// Searchable, filterable catalog screen supporting list & responsive grid layout.
class InventoryPage extends StatefulWidget {
  const InventoryPage({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddProduct() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditProductPage(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final items = controller.filteredProducts;
    final pad = ResponsiveLayout.horizontalPadding(context);
    final hasActiveFilters = controller.searchQuery.isNotEmpty ||
        controller.selectedCategory != 'All' ||
        controller.statusFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory (${items.length})'),
        actions: [
          if (hasActiveFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                controller.clearInventoryFilters();
              },
              child: const Text('Reset'),
            ),
          ThemeModeButton(
            themeMode: controller.themeMode,
            onToggle: controller.toggleThemeMode,
          ),
          const SizedBox(width: AppConstants.spaceSm),
        ],
      ),
      body: ResponsiveContentFrame(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, AppConstants.spaceXs, pad, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSearchBar(
                    controller: _searchController,
                    onChanged: controller.setSearchQuery,
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  CategoryFilterChips(
                    categories: controller.availableCategories,
                    selected: controller.selectedCategory,
                    onSelected: controller.setSelectedCategory,
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StatusFilterChip(
                          label: 'All Status',
                          selected: controller.statusFilter == null,
                          onTap: () => controller.setStatusFilter(null),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        _StatusFilterChip(
                          label: 'In Stock',
                          selected:
                              controller.statusFilter == StockStatus.inStock,
                          onTap: () =>
                              controller.setStatusFilter(StockStatus.inStock),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        _StatusFilterChip(
                          label: 'Low Stock',
                          selected:
                              controller.statusFilter == StockStatus.lowStock,
                          onTap: () =>
                              controller.setStatusFilter(StockStatus.lowStock),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        _StatusFilterChip(
                          label: 'Out of Stock',
                          selected:
                              controller.statusFilter == StockStatus.outOfStock,
                          onTap: () => controller
                              .setStatusFilter(StockStatus.outOfStock),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: items.isEmpty
                  ? EmptyStateView(
                      icon: Icons.inventory_2_outlined,
                      title: hasActiveFilters
                          ? 'No matching products'
                          : 'Your inventory is empty',
                      message: hasActiveFilters
                          ? 'Try adjusting your search query or clearing the active filters.'
                          : 'Tap Add Product to start tracking SKUs, stock levels, and value.',
                      actionLabel: hasActiveFilters ? null : 'Add Product',
                      onAction: hasActiveFilters ? null : _openAddProduct,
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final useTwoColumns = constraints.maxWidth >= 760;
                        if (!useTwoColumns) {
                          return ListView.separated(
                            padding: EdgeInsets.fromLTRB(
                              pad,
                              AppConstants.spaceMd,
                              pad,
                              96,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppConstants.spaceSm),
                            itemBuilder: (context, index) =>
                                _buildTile(items[index]),
                          );
                        }

                        return GridView.builder(
                          padding: EdgeInsets.fromLTRB(
                            pad,
                            AppConstants.spaceMd,
                            pad,
                            96,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: AppConstants.spaceMd,
                            crossAxisSpacing: AppConstants.spaceMd,
                            mainAxisExtent: 124,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) =>
                              _buildTile(items[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(Product product) {
    return ProductListTile(
      product: product,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(
            productId: product.id,
            controller: widget.controller,
          ),
        ),
      ),
      onQuickAdjust: () async {
        final updated = await StockAdjustmentSheet.show(
          context: context,
          product: product,
          controller: widget.controller,
        );
        if (updated == true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Updated stock for ${product.name}')),
          );
        }
      },
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
