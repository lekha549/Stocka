import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_image_card.dart';
import '../widgets/delete_product_dialog.dart';
import '../widgets/inventory_filter_sheet.dart';
import '../widgets/inventory_product_card.dart';
import '../widgets/notifications_bell_button.dart';
import '../widgets/product_list_tile.dart';
import '../widgets/stock_adjustment_sheet.dart';
import 'add_edit_product_page.dart';
import 'product_detail_page.dart';
import 'stock_management_page.dart';

/// Searchable, filterable catalog screen with studio banner artwork and responsive grid.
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
  bool _gridView = false;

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

  void _resetFilters() {
    _searchController.clear();
    widget.controller.clearInventoryFilters();
  }

  void _openFilterSheet() {
    InventoryFilterSheet.show(context, widget.controller);
  }

  void _openStockManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StockManagementPage(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final controller = widget.controller;
    final items = controller.filteredProducts;
    final pad = ResponsiveLayout.horizontalPadding(context);
    final hasActiveFilters = controller.hasActiveFilters;

    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory (${items.length})'),
        actions: [
          if (hasActiveFilters)
            TextButton(
              onPressed: _resetFilters,
              child: const Text('Reset'),
            ),
          NotificationsBellButton(controller: controller),
          IconButton(
            tooltip: 'Stock management',
            icon: const Icon(Icons.swap_vert_rounded),
            onPressed: _openStockManagement,
          ),
          ThemeModeButton(
            themeMode: controller.themeMode,
            onToggle: controller.toggleThemeMode,
          ),
          const SizedBox(width: AppConstants.spaceSm),
        ],
      ),
      body: ResponsiveContentFrame(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useTwoColumns = constraints.maxWidth >= 760;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    AppConstants.spaceXs,
                    pad,
                    AppConstants.spaceMd,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedEntrance(
                          child: ScreenHeroBanner(
                            assetPath: AppConstants.inventoryBannerAsset,
                            eyebrow: 'PRODUCT CATALOG',
                            icon: Icons.inventory_2_rounded,
                            title: 'Smart Stock List',
                            subtitle:
                                'Browse ${controller.products.length} tracked SKUs, filter health, and adjust counts in one tap',
                            height: 138,
                            lightOverlay: true,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        AppSearchBar(
                          controller: _searchController,
                          hintText: 'Search items, SKU, category...',
                          activeFilterCount: controller.activeFilterCount,
                          onFilterTap: _openFilterSheet,
                          onChanged: controller.setSearchQuery,
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        CategoryImageRail(
                          selected: controller.selectedCategory,
                          onSelected: controller.setSelectedCategory,
                          counts: _categoryCounts(controller),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _StatusFilterChip(
                                label: 'All Status',
                                selected: controller.statusFilter == null &&
                                    !controller.expiredOnly &&
                                    !controller.expiringSoonOnly,
                                onTap: () => controller.setStatusFilter(null),
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              _StatusFilterChip(
                                label: 'In Stock',
                                selected: controller.statusFilter ==
                                    StockStatus.inStock,
                                onTap: () => controller
                                    .setStatusFilter(StockStatus.inStock),
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              _StatusFilterChip(
                                label: 'Low Stock',
                                selected: controller.statusFilter ==
                                    StockStatus.lowStock,
                                onTap: () => controller
                                    .setStatusFilter(StockStatus.lowStock),
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              _StatusFilterChip(
                                label: 'Out of Stock',
                                selected: controller.statusFilter ==
                                    StockStatus.outOfStock,
                                onTap: () => controller
                                    .setStatusFilter(StockStatus.outOfStock),
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              _StatusFilterChip(
                                label: 'Expired',
                                selected: controller.expiredOnly,
                                onTap: () =>
                                    controller.setExpiredOnly(!controller.expiredOnly),
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              _StatusFilterChip(
                                label: 'Expiring Soon',
                                selected: controller.expiringSoonOnly,
                                onTap: () => controller.setExpiringSoonOnly(
                                  !controller.expiringSoonOnly,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceSm + 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Showing ${items.length} of ${controller.products.length} items',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SegmentedButton<bool>(
                              showSelectedIcon: false,
                              style: const ButtonStyle(
                                visualDensity: VisualDensity.compact,
                              ),
                              segments: const [
                                ButtonSegment<bool>(
                                  value: false,
                                  icon: Icon(Icons.view_list_rounded, size: 18),
                                  tooltip: 'List view',
                                ),
                                ButtonSegment<bool>(
                                  value: true,
                                  icon: Icon(Icons.grid_view_rounded, size: 18),
                                  tooltip: 'Grid view',
                                ),
                              ],
                              selected: {_gridView},
                              onSelectionChanged: (selection) {
                                setState(() => _gridView = selection.first);
                              },
                            ),
                          ],
                        ),
                        if (hasActiveFilters) ...[
                          const SizedBox(height: AppConstants.spaceSm),
                          Wrap(
                            spacing: AppConstants.spaceSm,
                            runSpacing: AppConstants.spaceXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (controller.searchQuery.trim().isNotEmpty)
                                InputChip(
                                  avatar: const Icon(
                                    Icons.search_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    controller.searchQuery.trim(),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onDeleted: () {
                                    _searchController.clear();
                                    controller.setSearchQuery('');
                                  },
                                ),
                              if (controller.selectedCategory != 'All')
                                InputChip(
                                  avatar: Icon(
                                    CategoryCatalog.iconFor(
                                      controller.selectedCategory,
                                    ),
                                    size: 16,
                                  ),
                                  label: Text(controller.selectedCategory),
                                  onDeleted: () =>
                                      controller.setSelectedCategory('All'),
                                ),
                              if (controller.expiredOnly)
                                InputChip(
                                  label: const Text('Expired'),
                                  onDeleted: () =>
                                      controller.setExpiredOnly(false),
                                )
                              else if (controller.expiringSoonOnly)
                                InputChip(
                                  label: const Text('Expiring Soon'),
                                  onDeleted: () =>
                                      controller.setExpiringSoonOnly(false),
                                )
                              else if (controller.statusFilter != null)
                                InputChip(
                                  label: Text(controller.statusFilter!.label),
                                  onDeleted: () =>
                                      controller.setStatusFilter(null),
                                ),
                              ActionChip(
                                avatar: const Icon(
                                  Icons.filter_alt_off_outlined,
                                  size: 16,
                                ),
                                label: const Text('Clear all'),
                                onPressed: _resetFilters,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: SingleChildScrollView(
                      child: EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: hasActiveFilters
                            ? 'No matching products'
                            : 'Your inventory is empty',
                        message: hasActiveFilters
                            ? 'Try adjusting your search query or clearing the active filters.'
                            : 'Tap Add Product to start tracking SKUs, stock levels, and value.',
                        actionLabel:
                            hasActiveFilters ? 'Clear filters' : 'Add Product',
                        onAction:
                            hasActiveFilters ? _resetFilters : _openAddProduct,
                        actionIcon: hasActiveFilters
                            ? Icons.filter_alt_off_outlined
                            : Icons.add_rounded,
                      ),
                    ),
                  )
                else if (_gridView)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(pad, AppConstants.spaceSm, pad, 104),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: constraints.maxWidth >= 1100
                            ? 4
                            : constraints.maxWidth >= 760
                                ? 3
                                : 2,
                        mainAxisSpacing: AppConstants.spaceSm + 2,
                        crossAxisSpacing: AppConstants.spaceSm + 2,
                        mainAxisExtent: 196,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) => AnimatedEntrance(
                        delayMs: (index * 35).clamp(0, 260),
                        child: InventoryProductCard(
                          product: items[index],
                          onTap: () => _openDetail(items[index]),
                        ),
                      ),
                    ),
                  )
                else if (useTwoColumns)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(pad, AppConstants.spaceSm, pad, 104),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppConstants.spaceMd,
                        crossAxisSpacing: AppConstants.spaceMd,
                        mainAxisExtent: 136,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) => AnimatedEntrance(
                        delayMs: (index * 35).clamp(0, 260),
                        child: _buildTile(items[index]),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      pad,
                      AppConstants.spaceSm,
                      pad,
                      104,
                    ),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppConstants.spaceSm + 2),
                      itemBuilder: (context, index) => AnimatedEntrance(
                        delayMs: (index * 35).clamp(0, 260),
                        child: _buildTile(items[index]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Map<String, int> _categoryCounts(InventoryController controller) {
    final counts = <String, int>{};
    for (final product in controller.products) {
      final category = CategoryCatalog.normalize(product.category);
      counts[category] = (counts[category] ?? 0) + 1;
    }
    return counts;
  }

  void _openDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          productId: product.id,
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openEdit(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditProductPage(
          controller: widget.controller,
          existingProduct: product,
        ),
      ),
    );
  }

  Widget _buildTile(Product product) {
    return ProductListTile(
      product: product,
      onTap: () => _openDetail(product),
      onEdit: () => _openEdit(product),
      onDelete: () => DeleteProductDialog.confirmAndDelete(
        context,
        widget.controller,
        product,
      ),
      onQuickAdjust: () => StockAdjustmentSheet.showAndNotify(
        context: context,
        product: product,
        controller: widget.controller,
      ),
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
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}
