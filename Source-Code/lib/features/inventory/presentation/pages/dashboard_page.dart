import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/metric_stat_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/stock_adjustment_sheet.dart';
import '../widgets/stock_movement_tile.dart';
import 'add_edit_product_page.dart';
import 'product_detail_page.dart';

/// Executive overview screen with KPI grid, low-stock alerts, and activity feed.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.controller,
    required this.onNavigateToInventory,
    required this.onNavigateToMovements,
  });

  final InventoryController controller;
  final void Function({StockStatus? statusFilter}) onNavigateToInventory;
  final VoidCallback onNavigateToMovements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = controller.summary;
    final alerts = controller.alertProducts;
    final recentMovements = controller.movements.take(4).toList();
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.inventory_2_rounded,
                color: theme.colorScheme.onPrimary,
                size: 18,
              ),
            ),
            const SizedBox(width: AppConstants.spaceSm + 2),
            const Text('Stocka'),
          ],
        ),
        actions: [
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
                  96,
                ),
                children: [
                  Text(
                    'Inventory Overview',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Real-time local stock snapshot across all categories',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  _KpiGrid(
                    columns: columns,
                    cards: [
                      MetricStatCard(
                        label: 'Total SKUs',
                        value: '${summary.totalSkus}',
                        icon: Icons.qr_code_2_rounded,
                        subtitle: '${summary.categoryCounts.length} categories',
                        onTap: () => onNavigateToInventory(),
                      ),
                      MetricStatCard(
                        label: 'Units On Hand',
                        value: '${summary.totalUnits}',
                        icon: Icons.layers_rounded,
                        accentColor: theme.colorScheme.secondary,
                        subtitle: 'Ready to ship',
                        onTap: () => onNavigateToInventory(),
                      ),
                      MetricStatCard(
                        label: 'Stock Value',
                        value: CurrencyFormatter.compact(summary.totalValue),
                        icon: Icons.account_balance_wallet_rounded,
                        accentColor: const Color(0xFF15803D),
                        subtitle: CurrencyFormatter.format(summary.totalValue),
                        onTap: () => onNavigateToInventory(),
                      ),
                      MetricStatCard(
                        label: 'Needs Restock',
                        value: '${summary.alertCount}',
                        icon: Icons.warning_amber_rounded,
                        accentColor: summary.outOfStockCount > 0
                            ? const Color(0xFFB91C1C)
                            : const Color(0xFFB45309),
                        subtitle:
                            '${summary.outOfStockCount} out · ${summary.lowStockCount} low',
                        onTap: () => onNavigateToInventory(
                          statusFilter: summary.outOfStockCount > 0
                              ? StockStatus.outOfStock
                              : StockStatus.lowStock,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                  if (summary.categoryCounts.isNotEmpty) ...[
                    const SectionHeader(title: 'Category Breakdown'),
                    const SizedBox(height: AppConstants.spaceSm),
                    _CategoryBreakdownCard(
                      totalSkus: summary.totalSkus,
                      categoryCounts: summary.categoryCounts,
                    ),
                    const SizedBox(height: AppConstants.spaceXl),
                  ],
                  SectionHeader(
                    title: 'Attention Required',
                    actionLabel: alerts.isEmpty ? null : 'View all',
                    onAction: alerts.isEmpty
                        ? null
                        : () => onNavigateToInventory(
                              statusFilter: StockStatus.lowStock,
                            ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  if (alerts.isEmpty)
                    AppCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: Text(
                              'All items are above their reorder levels.',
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
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${product.quantity} ${product.unit} left · Reorder at ${product.reorderLevel}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppConstants.spaceSm),
                                  StockStatusBadge(
                                    status: product.status,
                                    compact: true,
                                  ),
                                  const SizedBox(width: AppConstants.spaceXs),
                                  IconButton(
                                    tooltip: 'Restock item',
                                    icon: const Icon(
                                      Icons.add_box_rounded,
                                    ),
                                    color: theme.colorScheme.primary,
                                    onPressed: () => StockAdjustmentSheet.show(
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
                  const SizedBox(height: AppConstants.spaceXl),
                  SectionHeader(
                    title: 'Recent Activity',
                    actionLabel: recentMovements.isEmpty ? null : 'See log',
                    onAction:
                        recentMovements.isEmpty ? null : onNavigateToMovements,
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
                        child: StockMovementTile(movement: movement),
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
            if (i > 0) const SizedBox(height: AppConstants.spaceMd),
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.value} SKU${entry.value == 1 ? '' : 's'}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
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
