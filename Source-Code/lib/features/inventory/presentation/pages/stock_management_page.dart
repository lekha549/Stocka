import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/notifications_bell_button.dart';
import '../widgets/product_image.dart';
import '../widgets/stock_adjustment_sheet.dart';
import '../widgets/stock_item_picker_sheet.dart';
import '../widgets/stock_movement_tile.dart';
import 'product_detail_page.dart';

/// Stock management workspace combining Stock In / Stock Out actions and transaction history.
class StockManagementPage extends StatefulWidget {
  const StockManagementPage({
    super.key,
    required this.controller,
    this.initialTabIndex = 0,
    this.initialTransactionQuery = '',
  });

  final InventoryController controller;
  final int initialTabIndex;
  final String initialTransactionQuery;

  @override
  State<StockManagementPage> createState() => _StockManagementPageState();
}

class _StockManagementPageState extends State<StockManagementPage> {
  late final TextEditingController _itemSearchController;
  late final TextEditingController _txSearchController;

  @override
  void initState() {
    super.initState();
    _itemSearchController = TextEditingController();
    _txSearchController = TextEditingController(
      text: widget.initialTransactionQuery,
    );
    if (widget.initialTransactionQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.controller.setMovementFilter(null);
        widget.controller
            .setMovementSearchQuery(widget.initialTransactionQuery);
      });
    }
  }

  @override
  void dispose() {
    _itemSearchController.dispose();
    _txSearchController.dispose();
    super.dispose();
  }

  Future<void> _pickAndAdjust(BuildContext context, MovementType type) {
    return showQuickStockAdjustment(
      context: context,
      controller: widget.controller,
      type: type,
    );
  }

  Future<void> _adjustItem(
    BuildContext context,
    Product product,
    MovementType type,
  ) async {
    final fresh = widget.controller.findById(product.id) ?? product;
    await StockAdjustmentSheet.showAndNotify(
      context: context,
      product: fresh,
      controller: widget.controller,
      initialType: type,
    );
  }

  void _resetTransactionFilters() {
    _txSearchController.clear();
    widget.controller.clearMovementFilters();
  }

  List<Product> get _filteredItems {
    final tokens = _itemSearchController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    return widget.controller.products.where((product) {
      final haystack =
          '${product.name} ${product.sku} ${product.category} ${product.location}'
              .toLowerCase();
      return tokens.every(haystack.contains);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex,
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final controller = widget.controller;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Stock Management'),
              actions: [
                NotificationsBellButton(controller: controller),
                ThemeModeButton(
                  themeMode: controller.themeMode,
                  onToggle: controller.toggleThemeMode,
                ),
                const SizedBox(width: AppConstants.spaceSm),
              ],
              bottom: TabBar(
                tabs: [
                  const Tab(
                    icon: Icon(Icons.swap_vert_rounded),
                    text: 'Stock In / Out',
                  ),
                  Tab(
                    icon: const Icon(Icons.receipt_long_rounded),
                    text: 'Transactions (${controller.movements.length})',
                  ),
                ],
              ),
            ),
            body: ResponsiveContentFrame(
              child: TabBarView(
                children: [
                  Builder(
                    builder: (tabContext) => _buildOperationsTab(tabContext),
                  ),
                  Builder(
                    builder: (tabContext) =>
                        _buildTransactionsTab(tabContext),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOperationsTab(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;
    final pad = ResponsiveLayout.horizontalPadding(context);
    final isDark = theme.brightness == Brightness.dark;
    final inColor = isDark ? AppColors.stockInDark : AppColors.stockIn;
    final outColor = isDark ? AppColors.stockOutDark : AppColors.stockOut;
    final netUnits = controller.stockInUnits - controller.stockOutUnits;
    final items = _filteredItems;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        pad,
        AppConstants.spaceLg,
        pad,
        AppConstants.space2xl,
      ),
      children: [
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: _MovementStat(
                  label: 'Stock In',
                  value: '+${controller.stockInUnits}',
                  caption: '${controller.stockInTransactionCount} transactions',
                  color: inColor,
                ),
              ),
              Expanded(
                child: _MovementStat(
                  label: 'Stock Out',
                  value: '-${controller.stockOutUnits}',
                  caption:
                      '${controller.stockOutTransactionCount} transactions',
                  color: outColor,
                ),
              ),
              Expanded(
                child: _MovementStat(
                  label: 'Net Units',
                  value: netUnits >= 0 ? '+$netUnits' : '$netUnits',
                  caption: 'net movement',
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spaceMd),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () =>
                    _pickAndAdjust(context, MovementType.stockIn),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Stock In'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spaceMd),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _pickAndAdjust(context, MovementType.stockOut),
                icon: const Icon(Icons.remove_rounded, size: 18),
                label: const Text('Stock Out'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spaceLg),
        SectionHeader(
          title: 'Quick Stock In / Out',
          actionLabel: 'Transactions',
          onAction: () =>
              DefaultTabController.of(context).animateTo(1),
        ),
        const SizedBox(height: AppConstants.spaceSm),
        AppSearchBar(
          controller: _itemSearchController,
          hintText: 'Find item for stock in or out...',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppConstants.spaceMd),
        if (items.isEmpty)
          const AppCard(
            child: Text('No items match your search.'),
          )
        else
          ...items.map(
            (product) => Padding(
              padding: const EdgeInsets.only(
                bottom: AppConstants.spaceSm,
              ),
              child: AppCard(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                child: Row(
                  children: [
                    ProductImage(
                      product: product,
                      size: 46,
                      hero: false,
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
                          const SizedBox(height: 2),
                          Text(
                            '${product.quantity} ${product.unit} on hand · ${product.sku}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceSm),
                    IconButton.filledTonal(
                      tooltip: 'Stock In: ${product.name}',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(36, 36),
                        fixedSize: const Size(36, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                        backgroundColor: inColor.withValues(alpha: 0.14),
                        foregroundColor: inColor,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      onPressed: () =>
                          _adjustItem(context, product, MovementType.stockIn),
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    IconButton.outlined(
                      tooltip: 'Stock Out: ${product.name}',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(36, 36),
                        fixedSize: const Size(36, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                        foregroundColor: outColor,
                        side: BorderSide(
                          color: outColor.withValues(alpha: 0.4),
                        ),
                      ),
                      icon: const Icon(Icons.remove_rounded, size: 20),
                      onPressed: product.quantity <= 0
                          ? null
                          : () => _adjustItem(
                              context,
                              product,
                              MovementType.stockOut,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTransactionsTab(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;
    final pad = ResponsiveLayout.horizontalPadding(context);
    final transactions = controller.filteredMovements;

    final selectedSegment = switch (controller.movementFilter) {
      MovementType.stockIn => 'in',
      MovementType.stockOut => 'out',
      null => 'all',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            pad,
            AppConstants.spaceLg,
            pad,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSearchBar(
                controller: _txSearchController,
                hintText: 'Search item, SKU or transaction note...',
                onChanged: controller.setMovementSearchQuery,
              ),
              const SizedBox(height: AppConstants.spaceMd),
              SegmentedButton<String>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
                segments: const [
                  ButtonSegment(value: 'all', label: Text('All')),
                  ButtonSegment(value: 'in', label: Text('Stock In')),
                  ButtonSegment(value: 'out', label: Text('Stock Out')),
                ],
                selected: {selectedSegment},
                onSelectionChanged: (selection) {
                  final next = switch (selection.first) {
                    'in' => MovementType.stockIn,
                    'out' => MovementType.stockOut,
                    _ => null,
                  };
                  controller.setMovementFilter(next);
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Showing ${transactions.length} of ${controller.movements.length} transactions',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (controller.hasActiveMovementFilters)
                    TextButton(
                      onPressed: _resetTransactionFilters,
                      child: const Text('Reset'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: transactions.isEmpty
              ? EmptyStateView(
                  icon: Icons.receipt_long_rounded,
                  title: 'No transactions found',
                  message: controller.hasActiveMovementFilters
                      ? 'No stock transactions match the current filters.'
                      : 'Record a Stock In or Stock Out adjustment to build transaction history.',
                  actionLabel: controller.hasActiveMovementFilters
                      ? 'Clear filters'
                      : null,
                  onAction: controller.hasActiveMovementFilters
                      ? _resetTransactionFilters
                      : null,
                  actionIcon: Icons.filter_alt_off_rounded,
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    AppConstants.spaceSm,
                    pad,
                    AppConstants.space2xl,
                  ),
                  itemCount: transactions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppConstants.spaceSm),
                  itemBuilder: (context, index) {
                    final movement = transactions[index];
                    return StockMovementTile(
                      movement: movement,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(
                            productId: movement.productId,
                            controller: controller,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MovementStat extends StatelessWidget {
  const _MovementStat({
    required this.label,
    required this.value,
    required this.caption,
    required this.color,
  });

  final String label;
  final String value;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          caption,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
