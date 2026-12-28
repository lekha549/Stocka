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
import '../../domain/entities/expiry_alert.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_alert.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/notifications_bell_button.dart';
import '../widgets/stock_adjustment_sheet.dart';
import 'add_edit_product_page.dart';
import 'notifications_page.dart';
import 'product_detail_page.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  String _alertFilter = 'active';
  String _expiryTypeFilter = 'all';
  bool _showExpiryHistory = false;

  InventoryController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final theme = Theme.of(context);
    final summary = controller.summary;
    final expired = controller.expiredProducts;
    final lowStock = controller.products
        .where((p) => !p.isExpired && p.status == StockStatus.lowStock)
        .toList();
    final expiringSoon = controller.expiringSoonProducts;
    final outOfStock = controller.products
        .where((p) => !p.isExpired && p.status == StockStatus.outOfStock)
        .toList();
    final pad = ResponsiveLayout.horizontalPadding(context);
    final hasAlerts = expired.isNotEmpty ||
        expiringSoon.isNotEmpty ||
        lowStock.isNotEmpty ||
        outOfStock.isNotEmpty;
    final feedAlerts = _alertFilter == 'active'
        ? controller.activeStockAlerts
        : controller.stockAlerts;
    final baseExpiryAlerts = _showExpiryHistory
        ? controller.expiryAlerts
        : controller.activeExpiryAlerts;
    final expiryFeed = baseExpiryAlerts.where((a) {
      if (_expiryTypeFilter == 'expired') {
        return a.type == ExpiryAlertType.expired;
      }
      if (_expiryTypeFilter == 'expiringSoon') {
        return a.type == ExpiryAlertType.expiringSoon;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          NotificationsBellButton(controller: controller),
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
              const SizedBox(height: AppConstants.spaceLg),
              AppCard(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                onTap: () => NotificationsPage.open(context, controller),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppConstants.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Stocka updates and expiry reminders',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (controller.unreadNotificationCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(
                          right: AppConstants.spaceXs,
                        ),
                        child: Text(
                          '${controller.unreadNotificationCount} new',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              SectionHeader(
                title: 'Expiry Alerts',
                actionLabel: controller.unreadExpiryAlertCount > 0
                    ? 'Mark expiry read'
                    : null,
                onAction: controller.unreadExpiryAlertCount > 0
                    ? () => controller.markAllExpiryAlertsRead()
                    : null,
              ),
              const SizedBox(height: AppConstants.spaceSm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Automatic Expiry Alerts',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          style: const ButtonStyle(
                            visualDensity: VisualDensity.compact,
                          ),
                          segments: const [
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('On'),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('Off'),
                            ),
                          ],
                          selected: {controller.expiryAlertsEnabled},
                          onSelectionChanged: (selection) {
                            controller.setExpiryAlertsEnabled(selection.first);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Automatically alert for expired and soon-to-expire items',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Text(
                      'Warn before expiry',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXs),
                    Wrap(
                      spacing: AppConstants.spaceSm,
                      runSpacing: AppConstants.spaceXs,
                      children: [
                        for (final days
                            in AppConstants.expiryWarningDayOptions)
                          ChoiceChip(
                            label: Text('$days days'),
                            selected: controller.expiryWarningDays == days,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) =>
                                controller.setExpiryWarningDays(days),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      'Expired: ${expired.length} · Expiring soon: ${expiringSoon.length} · Unread: ${controller.unreadExpiryAlertCount}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: controller.expiryAlertsEnabled
                            ? AppColors.expired
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Wrap(
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceXs,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _expiryTypeFilter == 'all',
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) =>
                        setState(() => _expiryTypeFilter = 'all'),
                  ),
                  ChoiceChip(
                    label: const Text('Expired'),
                    selected: _expiryTypeFilter == 'expired',
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) =>
                        setState(() => _expiryTypeFilter = 'expired'),
                  ),
                  ChoiceChip(
                    label: const Text('Expiring Soon'),
                    selected: _expiryTypeFilter == 'expiringSoon',
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) =>
                        setState(() => _expiryTypeFilter = 'expiringSoon'),
                  ),
                  ChoiceChip(
                    label: const Text('History'),
                    selected: _showExpiryHistory,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (selected) =>
                        setState(() => _showExpiryHistory = selected),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceMd),
              if (expiryFeed.isEmpty)
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.event_available_rounded,
                        color: AppColors.inStock,
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _showExpiryHistory
                                  ? 'No expiry alert history yet'
                                  : 'No active expiry alerts',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Expired and soon-to-expire items within your ${controller.expiryWarningDays}-day alert window appear here automatically.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ...expiryFeed.map(
                  (alert) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppConstants.spaceSm,
                    ),
                    child: _buildExpiryAlertCard(context, alert, theme),
                  ),
                ),
                if (_showExpiryHistory &&
                    controller.expiryAlerts.any((a) => a.isResolved))
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: controller.clearResolvedExpiryAlerts,
                      child: const Text('Clear resolved expiry'),
                    ),
                  ),
              ],
              const SizedBox(height: AppConstants.spaceXl),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Automatic Low Stock Alerts',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Automatically alert when an item drops to its reorder level',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Switch(
                          value: controller.lowStockAlertsEnabled,
                          onChanged: (value) =>
                              controller.setLowStockAlertsEnabled(value),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      'Active alerts: ${controller.activeStockAlertCount} · Unread: ${controller.unreadStockAlertCount}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: controller.lowStockAlertsEnabled
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceXl),
              SectionHeader(
                title: 'Automatic Alerts',
                actionLabel: controller.unreadStockAlertCount > 0
                    ? 'Mark all read'
                    : null,
                onAction: controller.unreadStockAlertCount > 0
                    ? () => controller.markAllStockAlertsRead()
                    : null,
              ),
              const SizedBox(height: AppConstants.spaceSm),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: [
                    const ButtonSegment(
                      value: 'active',
                      label: Text('Active'),
                    ),
                    ButtonSegment(
                      value: 'all',
                      label: Text('All Alerts (${controller.stockAlerts.length})'),
                    ),
                  ],
                  selected: {_alertFilter},
                  onSelectionChanged: (selection) {
                    setState(() => _alertFilter = selection.first);
                  },
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              if (feedAlerts.isEmpty)
                AppCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_off_outlined,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _alertFilter == 'active'
                                  ? 'No active automatic alerts'
                                  : 'No alert history yet',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Alerts appear here automatically when stock falls to or below an item\'s reorder level.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ...feedAlerts.map(
                  (alert) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppConstants.spaceSm,
                    ),
                    child: _buildStockAlertCard(context, alert, theme),
                  ),
                ),
                if (_alertFilter == 'all' &&
                    controller.stockAlerts.any((a) => a.isResolved))
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: controller.clearResolvedStockAlerts,
                      child: const Text('Clear resolved'),
                    ),
                  ),
              ],
              const SizedBox(height: AppConstants.spaceLg),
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
                  const SizedBox(height: AppConstants.spaceXl),
                ],
                if (expiringSoon.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Expiring Soon (${expiringSoon.length})',
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  ...expiringSoon.map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spaceSm,
                      ),
                      child: _buildAlertCard(
                        context,
                        product,
                        theme,
                        subtitle:
                            '${product.expiryStatusLabel} · ${product.expiryDate == null ? '' : DateFormatter.shortDate(product.expiryDate!)}',
                        expiringSoon: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                ],
                if (lowStock.isNotEmpty) ...[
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
                  const SizedBox(height: AppConstants.spaceXl),
                ],
                if (outOfStock.isNotEmpty) ...[
                  SectionHeader(title: 'Out of Stock (${outOfStock.length})'),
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
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpiryAlertCard(
    BuildContext context,
    ExpiryAlert alert,
    ThemeData theme,
  ) {
    final isExpired = alert.type == ExpiryAlertType.expired;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = alert.isResolved
        ? (isDark ? AppColors.inStockDark : AppColors.inStock)
        : isExpired
            ? (isDark ? AppColors.expiredDark : AppColors.expired)
            : (isDark ? AppColors.lowStockDark : AppColors.lowStock);
    final bgColor = alert.isResolved
        ? (isDark ? AppColors.inStockBgDark : AppColors.inStockBg)
        : isExpired
            ? (isDark ? AppColors.expiredBgDark : AppColors.expiredBg)
            : (isDark ? AppColors.lowStockBgDark : AppColors.lowStockBg);
    final tagLabel = alert.isResolved
        ? 'Resolved'
        : (alert.isRead ? alert.type.label : 'New');
    final product = controller.findById(alert.productId);

    void openDetails() {
      controller.markExpiryAlertRead(alert.id);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(
            productId: alert.productId,
            controller: controller,
          ),
        ),
      );
    }

    return AppCard(
      onTap: openDetails,
      padding: const EdgeInsets.all(AppConstants.spaceMd + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Icon(
                  alert.isResolved
                      ? Icons.check_circle_outline_rounded
                      : isExpired
                          ? Icons.event_busy_rounded
                          : Icons.hourglass_top_rounded,
                  size: 20,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.productName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alert.detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Expiry ${DateFormatter.shortDate(alert.expiryDate)} · ${alert.productSku}',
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
              _AlertTag(
                label: tagLabel,
                color: accentColor,
                backgroundColor: bgColor,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!alert.isResolved && product != null)
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddEditProductPage(
                        controller: controller,
                        existingProduct: product,
                      ),
                    ),
                  ),
                  icon: const Icon(
                    Icons.edit_calendar_outlined,
                    size: 18,
                  ),
                  label: const Text('Edit Expiry'),
                ),
              if (!alert.isRead)
                TextButton(
                  onPressed: () => controller.markExpiryAlertRead(alert.id),
                  child: const Text('Mark read'),
                ),
              IconButton(
                tooltip: 'Dismiss expiry alert',
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.dismissExpiryAlert(alert.id),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockAlertCard(
    BuildContext context,
    StockAlert alert,
    ThemeData theme,
  ) {
    final isOut = alert.type == StockAlertType.outOfStock;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = alert.isResolved
        ? (isDark ? AppColors.inStockDark : AppColors.inStock)
        : isOut
            ? (isDark ? AppColors.outOfStockDark : AppColors.outOfStock)
            : (isDark ? AppColors.lowStockDark : AppColors.lowStock);
    final bgColor = alert.isResolved
        ? (isDark ? AppColors.inStockBgDark : AppColors.inStockBg)
        : isOut
            ? (isDark ? AppColors.outOfStockBgDark : AppColors.outOfStockBg)
            : (isDark ? AppColors.lowStockBgDark : AppColors.lowStockBg);
    final tagLabel = alert.isResolved
        ? 'Resolved'
        : (alert.isRead ? alert.type.label : 'New');
    final product = controller.findById(alert.productId);

    void openDetails() {
      controller.markStockAlertRead(alert.id);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(
            productId: alert.productId,
            controller: controller,
          ),
        ),
      );
    }

    return AppCard(
      onTap: openDetails,
      padding: const EdgeInsets.all(AppConstants.spaceMd + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Icon(
                  alert.isResolved
                      ? Icons.check_circle_outline_rounded
                      : isOut
                          ? Icons.inventory_2_outlined
                          : Icons.trending_down_rounded,
                  size: 20,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.productName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alert.detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${DateFormatter.relative(alert.createdAt)} · ${alert.productSku}',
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
              _AlertTag(
                label: tagLabel,
                color: accentColor,
                backgroundColor: bgColor,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppConstants.spaceXs,
            children: [
              if (!alert.isResolved && product != null)
                TextButton.icon(
                  onPressed: () => StockAdjustmentSheet.showAndNotify(
                    context: context,
                    product: product,
                    controller: controller,
                    initialType: MovementType.stockIn,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Restock'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              if (!alert.isRead)
                TextButton(
                  onPressed: () =>
                      controller.markStockAlertRead(alert.id),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Mark read'),
                ),
              IconButton(
                tooltip: 'Dismiss alert',
                onPressed: () => controller.dismissStockAlert(alert.id),
                icon: const Icon(Icons.close_rounded, size: 20),
                style: IconButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    Product product,
    ThemeData theme, {
    required String subtitle,
    bool expired = false,
    bool expiringSoon = false,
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
                  : product.status == StockStatus.outOfStock && !expiringSoon
                      ? AppColors.outOfStockBg
                      : AppColors.lowStockBg,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Icon(
              expired
                  ? Icons.event_busy_rounded
                  : expiringSoon
                      ? Icons.hourglass_top_rounded
                      : product.status == StockStatus.outOfStock
                          ? Icons.inventory_2_outlined
                          : Icons.trending_down_rounded,
              size: 20,
              color: expired
                  ? AppColors.expired
                  : product.status == StockStatus.outOfStock && !expiringSoon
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
          if (expiringSoon)
            _AlertTag(
              label: 'Expiring Soon',
              color: AppColors.lowStock,
              backgroundColor: AppColors.lowStockBg,
            )
          else
            StockStatusBadge(
              status: product.status,
              compact: true,
              expired: expired,
            ),
          if (expiringSoon) ...[
            const SizedBox(width: AppConstants.spaceXs),
            IconButton.filledTonal(
              tooltip: 'Edit expiry date',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_calendar_outlined, size: 18),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddEditProductPage(
                    controller: controller,
                    existingProduct: product,
                  ),
                ),
              ),
            ),
          ],
          if (!expired && !expiringSoon) ...[
            const SizedBox(width: AppConstants.spaceXs),
            IconButton.filledTonal(
              tooltip: 'Restock item',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add_rounded, size: 18),
              onPressed: () => StockAdjustmentSheet.showAndNotify(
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

class _AlertTag extends StatelessWidget {
  const _AlertTag({
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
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
