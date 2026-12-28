import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/metric_stat_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_image_card.dart';
import '../widgets/notifications_bell_button.dart';
import '../widgets/stock_adjustment_sheet.dart';
import '../widgets/stock_item_picker_sheet.dart';
import '../widgets/stock_movement_tile.dart';
import 'add_edit_product_page.dart';
import 'product_detail_page.dart';

/// Executive overview screen featuring hero banner artwork, animated KPIs, and alerts.
class _ExpiryAlertBanner extends StatelessWidget {
  const _ExpiryAlertBanner({
    required this.expiredCount,
    required this.expiringSoonCount,
    required this.windowDays,
    required this.onViewAll,
    required this.onShowExpired,
    required this.onShowExpiringSoon,
  });

  final int expiredCount;
  final int expiringSoonCount;
  final int windowDays;
  final VoidCallback? onViewAll;
  final VoidCallback onShowExpired;
  final VoidCallback onShowExpiringSoon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onViewAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.expiredBg,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: const Icon(
                  Icons.event_busy_rounded,
                  color: AppColors.expired,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expiry Alerts',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$expiredCount expired · $expiringSoonCount expiring within $windowDays days',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShowExpired,
                  icon: const Icon(Icons.event_busy_rounded, size: 16),
                  label: Text('Expired ($expiredCount)'),
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShowExpiringSoon,
                  icon: const Icon(Icons.hourglass_top_rounded, size: 16),
                  label: Text('Expiring Soon ($expiringSoonCount)'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.controller,
    required this.onNavigateToInventory,
    required this.onNavigateToMovements,
    this.onNavigateToCategory,
    this.onNavigateToAlerts,
  });

  final InventoryController controller;
  final void Function({
    StockStatus? statusFilter,
    bool expiredOnly,
    bool expiringSoonOnly,
  }) onNavigateToInventory;
  final VoidCallback onNavigateToMovements;
  final ValueChanged<String>? onNavigateToCategory;
  final VoidCallback? onNavigateToAlerts;

  Map<String, int> _normalizedCategoryCounts(List<Product> products) {
    final counts = <String, int>{};
    for (final product in products) {
      final category = CategoryCatalog.normalize(product.category);
      counts[category] = (counts[category] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = controller.summary;
    final alerts = controller.alertProducts;
    final recentMovements = controller.movements.take(4).toList();
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            AppBrandBadge(size: 34),
            SizedBox(width: AppConstants.spaceSm + 2),
            Text('Stocka'),
          ],
        ),
        actions: [
          NotificationsBellButton(controller: controller),
          if (onNavigateToAlerts != null)
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final unread = controller.totalUnreadAlertCount;
                return IconButton(
                  tooltip: 'Open alerts',
                  onPressed: onNavigateToAlerts,
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                );
              },
            ),
          ThemeModeButton(
            themeMode: controller.themeMode,
            onToggle: controller.toggleThemeMode,
          ),
          const SizedBox(width: AppConstants.spaceSm),
        ],
      ),
      body: ResponsiveContentFrame(
        child: RefreshIndicator(
          onRefresh: controller.loadAll,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = ResponsiveLayout.kpiColumns(constraints.maxWidth);
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  pad,
                  AppConstants.spaceSm,
                  pad,
                  104,
                ),
                children: [
                  AnimatedEntrance(
                    delayMs: 0,
                    child: ScreenHeroBanner(
                      assetPath: AppConstants.dashboardHeroAsset,
                      eyebrow: 'LIVE SNAPSHOT',
                      icon: Icons.auto_awesome_rounded,
                      title: 'Inventory Overview',
                      subtitle:
                          '${summary.totalSkus} active SKUs valued at ${CurrencyFormatter.compact(summary.totalValue)} across ${summary.categoryCounts.length} categories',
                      height: 168,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  AnimatedEntrance(
                    delayMs: 80,
                    child: _KpiGrid(
                      columns: columns,
                      cards: [
                        MetricStatCard(
                          label: 'Total Stock',
                          value: '${summary.totalSkus}',
                          icon: Icons.inventory_2_rounded,
                          subtitle:
                              '${summary.totalUnits} units · ${CurrencyFormatter.compact(summary.totalValue)}',
                          onTap: () => onNavigateToInventory(),
                        ),
                        MetricStatCard(
                          label: 'Available Items',
                          value: '${summary.availableItems}',
                          icon: Icons.check_circle_outline_rounded,
                          accentColor: AppColors.inStock,
                          subtitle: 'Ready to use or sell',
                          onTap: () => onNavigateToInventory(
                            statusFilter: StockStatus.inStock,
                          ),
                        ),
                        MetricStatCard(
                          label: 'Low Stock',
                          value: '${summary.lowStockCount}',
                          icon: Icons.notifications_active_rounded,
                          accentColor: AppColors.lowStock,
                          subtitle:
                              '${summary.outOfStockCount} out of stock',
                          onTap: () => onNavigateToInventory(
                            statusFilter: StockStatus.lowStock,
                          ),
                        ),
                        MetricStatCard(
                          label: 'Expired Items',
                          value: '${summary.expiredCount}',
                          icon: Icons.event_busy_rounded,
                          accentColor: AppColors.expired,
                          subtitle:
                              '${summary.expiringSoonCount} expiring soon',
                          onTap: () => onNavigateToInventory(
                            expiredOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.expiredProducts.isNotEmpty ||
                      controller.expiringSoonProducts.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceLg),
                    AnimatedEntrance(
                      delayMs: 90,
                      child: _ExpiryAlertBanner(
                        expiredCount: controller.expiredProducts.length,
                        expiringSoonCount:
                            controller.expiringSoonProducts.length,
                        windowDays: controller.expiryWarningDays,
                        onViewAll: onNavigateToAlerts,
                        onShowExpired: () =>
                            onNavigateToInventory(expiredOnly: true),
                        onShowExpiringSoon: () => onNavigateToInventory(
                          expiringSoonOnly: true,
                        ),
                      ),
                    ),
                  ],
                  AnimatedEntrance(
                    delayMs: 100,
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionHeader(
                            title: 'Stock Management',
                            actionLabel: 'View History',
                            onAction: onNavigateToMovements,
                          ),
                          const SizedBox(height: AppConstants.spaceSm),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.tonalIcon(
                                  onPressed: () => showQuickStockAdjustment(
                                    context: context,
                                    controller: controller,
                                    type: MovementType.stockIn,
                                  ),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('Stock In'),
                                  style: FilledButton.styleFrom(
                                    minimumSize:
                                        const Size.fromHeight(44),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppConstants.spaceMd),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => showQuickStockAdjustment(
                                    context: context,
                                    controller: controller,
                                    type: MovementType.stockOut,
                                  ),
                                  icon:
                                      const Icon(Icons.remove_rounded, size: 18),
                                  label: const Text('Stock Out'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize:
                                        const Size.fromHeight(44),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                  if (summary.categoryCounts.isNotEmpty) ...[
                    AnimatedEntrance(
                      delayMs: 140,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (onNavigateToCategory != null) ...[
                            CategoryImageRail(
                              title: 'Browse Categories',
                              selected: 'All',
                              counts: _normalizedCategoryCounts(
                                controller.products,
                              ),
                              onSelected: (category) {
                                if (category != 'All') {
                                  onNavigateToCategory?.call(category);
                                }
                              },
                            ),
                            const SizedBox(height: AppConstants.spaceXl),
                          ],
                          const SectionHeader(title: 'Category Breakdown'),
                          const SizedBox(height: AppConstants.spaceSm),
                          _CategoryBreakdownCard(
                            totalSkus: summary.totalSkus,
                            categoryCounts: summary.categoryCounts,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXl),
                  ],
                  AnimatedEntrance(
                    delayMs: 200,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: 'Attention Required',
                          actionLabel: alerts.isEmpty ? null : 'View all',
                          onAction: alerts.isEmpty
                              ? null
                              : () => summary.expiredCount > 0
                                  ? onNavigateToInventory(expiredOnly: true)
                                  : onNavigateToInventory(
                                      statusFilter: StockStatus.lowStock,
                                    ),
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        if (alerts.isEmpty)
                          AppCard(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: AppColors.inStockBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.inStock,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppConstants.spaceMd),
                                Expanded(
                                  child: Text(
                                    'All items are in stock, above reorder levels, and not expired.',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...alerts.take(4).map(
                                (product) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppConstants.spaceSm,
                                  ),
                                  child: AppCard(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailPage(
                                          productId: product.id,
                                          controller: controller,
                                        ),
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(
                                      AppConstants.spaceMd + 2,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                product.name,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                product.isExpired &&
                                                        product.expiryDate !=
                                                            null
                                                    ? 'Expired ${DateFormatter.shortDate(product.expiryDate!)} · ${product.quantity} ${product.unit} on hand'
                                                    : '${product.quantity} ${product.unit} left · Reorder at ${product.reorderLevel}',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          width: AppConstants.spaceSm,
                                        ),
                                        StockStatusBadge(
                                          status: product.status,
                                          compact: true,
                                          expired: product.isExpired,
                                        ),
                                        const SizedBox(
                                          width: AppConstants.spaceXs,
                                        ),
                                        IconButton.filledTonal(
                                          tooltip: 'Restock item',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                          onPressed: () =>
                                              StockAdjustmentSheet
                                                  .showAndNotify(
                                            context: context,
                                            product: product,
                                            controller: controller,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                  AnimatedEntrance(
                    delayMs: 260,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: 'Recent Activity',
                          actionLabel:
                              recentMovements.isEmpty ? null : 'See log',
                          onAction: recentMovements.isEmpty
                              ? null
                              : onNavigateToMovements,
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        if (recentMovements.isEmpty)
                          EmptyStateView(
                            icon: Icons.history_rounded,
                            title: 'No activity yet',
                            message:
                                'Add products or adjust stock counts to build your audit trail.',
                            actionLabel: 'Add Product',
                            onAction: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddEditProductPage(controller: controller),
                              ),
                            ),
                          )
                        else
                          ...recentMovements.map(
                            (movement) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppConstants.spaceSm,
                              ),
                              child: StockMovementTile(
                                movement: movement,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailPage(
                                      productId: movement.productId,
                                      controller: controller,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.columns,
    required this.cards,
  });

  final int columns;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += columns) {
      final slice = cards.skip(i).take(columns).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < slice.length; j++) ...[
                if (j > 0) const SizedBox(width: AppConstants.spaceMd),
                Expanded(child: slice[j]),
              ],
            ],
          ),
        ),
      );
      if (i + columns < cards.length) {
        rows.add(const SizedBox(height: AppConstants.spaceMd));
      }
    }
    return Column(children: rows);
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({
    required this.totalSkus,
    required this.categoryCounts,
  });

  final int totalSkus;
  final Map<String, int> categoryCounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(height: AppConstants.spaceMd + 2),
            Builder(
              builder: (context) {
                final entry = entries[i];
                final ratio = totalSkus == 0 ? 0.0 : entry.value / totalSkus;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.value} SKU${entry.value == 1 ? '' : 's'}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: ratio),
                        duration: Duration(milliseconds: 520 + (i * 90)),
                        curve: Curves.easeOutCubic,
                        builder: (context, animatedValue, _) {
                          return LinearProgressIndicator(
                            value: animatedValue,
                            minHeight: 8,
                            color: theme.colorScheme.primary,
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
