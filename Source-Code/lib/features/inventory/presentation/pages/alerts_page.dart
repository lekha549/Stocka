import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stock_status_badge.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/stock_adjustment_sheet.dart';
import 'add_edit_product_page.dart';
import 'product_detail_page.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = controller.summary;
    final expired = controller.expiredProducts;
    final lowStock = controller.products
        .where((p) => !p.isExpired && p.status == StockStatus.lowStock)
        .toList();
    final outOfStock = controller.products
        .where((p) => !p.isExpired && p.status == StockStatus.outOfStock)
        .toList();
    final pad = ResponsiveLayout.horizontalPadding(context);
    final hasAlerts = expired.isNotEmpty ||
        lowStock.isNotEmpty ||
        outOfStock.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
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
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, AppConstants.spaceSm, pad, 104),
            children: [
              AnimatedEntrance(
                child: ScreenHeroBanner(
                  assetPath: AppConstants.activityBannerAsset,
                  eyebrow: 'ALERT CENTER',
                  icon: Icons.notifications_active_rounded,
                  title: 'Alerts & Warnings',
                  subtitle: hasAlerts
                      ? '${summary.alertCount} items need attention across expiry and stock levels'
                      : 'Everything is up to date with no open alerts',
                  height: 150,
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              AnimatedEntrance(
                delayMs: 80,
                child: Row(
                  children: [
                    Expanded(
                      child: _AlertCountCard(
                        label: 'Expired',
                        count: expired.length,
                        icon: Icons.event_busy_rounded,
                        color: AppColors.expired,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceSm),
                    Expanded(
                      child: _AlertCountCard(
                        label: 'Low Stock',
                        count: lowStock.length,
                        icon: Icons.trending_down_rounded,
                        color: AppColors.lowStock,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceSm),
                    Expanded(
                      child: _AlertCountCard(
                        label: 'Out of Stock',
                        count: outOfStock.length,
                        icon: Icons.inventory_2_outlined,
                        color: AppColors.outOfStock,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceXl),
              if (!hasAlerts)
                EmptyStateView(
                  icon: Icons.verified_rounded,
                  title: 'All clear',
                  message:
                      'No expired, low-stock, or depleted items right now. Add products or adjust stock to see alerts here.',
                  actionLabel: 'Add Product',
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddEditProductPage(controller: controller),
                    ),
                  ),
                )
              else ...[
                if (expired.isNotEmpty) ...[
                  AnimatedEntrance(
                    delayMs: 120,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(title: 'Expired Items (${expired.length})'),
                        const SizedBox(height: AppConstants.spaceSm),
                        ...expired.map(
                          (product) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppConstants.spaceSm,
                            ),
                            child: _buildAlertCard(
                              context,
                              product,
                              theme,
                              subtitle: product.expiryDate == null
                                  ? 'Past expiry date'
                                  : 'Expired ${DateFormatter.shortDate(product.expiryDate!)} · ${product.quantity} ${product.unit} on hand',
                              expired: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                ],
                if (lowStock.isNotEmpty) ...[
                  AnimatedEntrance(
                    delayMs: 160,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(title: 'Low Stock (${lowStock.length})'),
                        const SizedBox(height: AppConstants.spaceSm),
                        ...lowStock.map(
                          (product) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppConstants.spaceSm,
                            ),
                            child: _buildAlertCard(
                              context,
                              product,
                              theme,
                              subtitle:
                                  '${product.quantity} ${product.unit} left · Reorder at ${product.reorderLevel}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                ],
                if (outOfStock.isNotEmpty) ...[
                  AnimatedEntrance(
                    delayMs: 200,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                            title: 'Out of Stock (${outOfStock.length})'),
                        const SizedBox(height: AppConstants.spaceSm),
                        ...outOfStock.map(
                          (product) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppConstants.spaceSm,
                            ),
                            child: _buildAlertCard(
                              context,
                              product,
                              theme,
                              subtitle:
                                  'Reorder at ${product.reorderLevel} ${product.unit} · ${product.supplier}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    Product product,
    ThemeData theme, {
    required String subtitle,
    bool expired = false,
  }) {
    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(
            productId: product.id,
            controller: controller,
          ),
        ),
      ),
      padding: const EdgeInsets.all(AppConstants.spaceMd + 2),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: expired
                  ? AppColors.expiredBg
                  : product.status == StockStatus.outOfStock
                      ? AppColors.outOfStockBg
                      : AppColors.lowStockBg,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Icon(
              expired
                  ? Icons.event_busy_rounded
                  : product.status == StockStatus.outOfStock
                      ? Icons.inventory_2_outlined
                      : Icons.trending_down_rounded,
              size: 20,
              color: expired
                  ? AppColors.expired
                  : product.status == StockStatus.outOfStock
                      ? AppColors.outOfStock
                      : AppColors.lowStock,
            ),
          ),
          const SizedBox(width: AppConstants.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spaceSm),
          StockStatusBadge(
            status: product.status,
            compact: true,
            expired: expired,
          ),
          if (!expired) ...[
            const SizedBox(width: AppConstants.spaceXs),
            IconButton.filledTonal(
              tooltip: 'Restock item',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add_rounded, size: 18),
              onPressed: () => StockAdjustmentSheet.show(
                context: context,
                product: product,
                controller: controller,
                initialType: MovementType.stockIn,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertCountCard extends StatelessWidget {
  const _AlertCountCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            '$count',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
