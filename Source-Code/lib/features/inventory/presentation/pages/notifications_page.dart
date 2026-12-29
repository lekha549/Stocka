import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/stocka_notification.dart';
import '../controllers/inventory_controller.dart';
import 'add_edit_product_page.dart';
import 'product_detail_page.dart';

/// In-app Notification Center for Stocka updates and expiry reminders.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    super.key,
    required this.controller,
    this.initialFilter = 'all',
  });

  final InventoryController controller;
  final String initialFilter;

  static Future<void> open(
    BuildContext context,
    InventoryController controller, {
    String initialFilter = 'all',
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsPage(
          controller: controller,
          initialFilter: initialFilter,
        ),
      ),
    );
  }

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late String _filter = widget.initialFilter;
  bool _unreadOnly = false;

  InventoryController get controller => widget.controller;

  List<StockaNotification> get _visibleNotifications {
    return controller.notifications.where((n) {
      if (_filter == 'updates' &&
          n.category != StockaNotificationCategory.stockaUpdate) {
        return false;
      }
      if (_filter == 'reminders' &&
          n.category != StockaNotificationCategory.expiryReminder) {
        return false;
      }
      if (_unreadOnly && n.isRead) return false;
      return true;
    }).toList();
  }

  Future<void> _checkRemindersNow() async {
    if (!controller.expiryRemindersEnabled) {
      _showMessage('Expiry reminders are turned off');
      return;
    }
    final added = await controller.refreshExpiryReminders();
    if (!mounted) return;
    _showMessage(
      added > 0
          ? 'Created $added new expiry reminder${added == 1 ? '' : 's'}'
          : 'Expiry reminders checked - no new reminders',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openTarget(StockaNotification notification) async {
    await controller.markNotificationRead(notification.id);
    if (!mounted) return;
    final productId = notification.productId;
    final product =
        productId == null ? null : controller.findById(productId);
    if (product == null) return;
    if (notification.category ==
        StockaNotificationCategory.expiryReminder) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AddEditProductPage(
            controller: controller,
            existingProduct: product,
          ),
        ),
      );
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProductDetailPage(
            controller: controller,
            productId: product.id,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final pad = ResponsiveLayout.horizontalPadding(context);
        final items = _visibleNotifications;
        final hasReadNotifications =
            controller.notifications.any((n) => n.isRead);
        final emptyMessage = controller.notifications.isEmpty
            ? 'No notifications yet'
            : _unreadOnly
                ? 'No unread notifications'
                : 'No notifications in this filter';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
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
                padding: EdgeInsets.fromLTRB(
                  pad,
                  AppConstants.spaceSm,
                  pad,
                  104,
                ),
                children: [
                  AnimatedEntrance(
                    child: ScreenHeroBanner(
                      assetPath: AppConstants.activityBannerAsset,
                      eyebrow: 'NOTIFICATIONS',
                      icon: Icons.notifications_active_rounded,
                      title: 'Notification Center',
                      subtitle:
                          '${controller.unreadNotificationCount} unread · ${controller.notifications.length} total notifications',
                      height: 150,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  AnimatedEntrance(
                    delayMs: 60,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SectionHeader(title: 'Preferences'),
                        const SizedBox(height: AppConstants.spaceSm),
                        AppCard(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Stocka Updates'),
                                subtitle: const Text(
                                  'New, edited and deleted items, Stock In/Out and low stock events',
                                ),
                                value:
                                    controller.stockaUpdatesNotificationsEnabled,
                                onChanged: controller
                                    .setStockaUpdatesNotificationsEnabled,
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Expiry Reminders'),
                                subtitle: const Text(
                                  'Remind when items enter the reminder window, expire today or expire',
                                ),
                                value: controller.expiryRemindersEnabled,
                                onChanged: controller
                                    .setExpiryRemindersEnabled,
                              ),
                              const Divider(
                                height: AppConstants.spaceLg,
                              ),
                              Text(
                                'Remind before expiry',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(
                                height: AppConstants.spaceSm,
                              ),
                              Wrap(
                                spacing: AppConstants.spaceSm,
                                runSpacing: AppConstants.spaceSm,
                                children: [
                                  for (final days
                                      in AppConstants
                                          .expiryReminderLeadDayOptions)
                                    ChoiceChip(
                                      label: Text('$days days'),
                                      selected:
                                          controller.expiryReminderLeadDays ==
                                              days,
                                      showCheckmark: false,
                                      onSelected: (_) => controller
                                          .setExpiryReminderLeadDays(days),
                                    ),
                                ],
                              ),
                              const SizedBox(
                                height: AppConstants.spaceMd,
                              ),
                              OutlinedButton.icon(
                                onPressed: _checkRemindersNow,
                                icon: const Icon(
                                  Icons.notifications_active_outlined,
                                  size: 18,
                                ),
                                label: const Text('Check reminders now'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  SectionHeader(
                    title: 'Notification Feed',
                    actionLabel: controller.unreadNotificationCount > 0
                        ? 'Mark all read'
                        : null,
                    onAction: controller.unreadNotificationCount > 0
                        ? () => controller.markAllNotificationsRead()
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
                      segments: const [
                        ButtonSegment(value: 'all', label: Text('All')),
                        ButtonSegment(
                          value: 'updates',
                          label: Text('Updates'),
                        ),
                        ButtonSegment(
                          value: 'reminders',
                          label: Text('Reminders'),
                        ),
                      ],
                      selected: {_filter},
                      onSelectionChanged: (selection) {
                        setState(() => _filter = selection.first);
                      },
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Wrap(
                    spacing: AppConstants.spaceXs,
                    runSpacing: AppConstants.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilterChip(
                        label: const Text('Unread only'),
                        selected: _unreadOnly,
                        showCheckmark: false,
                        onSelected: (value) {
                          setState(() => _unreadOnly = value);
                        },
                      ),
                      if (hasReadNotifications)
                        TextButton(
                          onPressed: controller.clearReadNotifications,
                          child: const Text('Clear read'),
                        ),
                      if (controller.notifications.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              controller.clearAllNotifications(),
                          child: const Text('Clear all'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  if (items.isEmpty)
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppConstants.spaceXl,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 42,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(
                              height: AppConstants.spaceSm,
                            ),
                            Text(
                              emptyMessage,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(
                              height: AppConstants.spaceXs,
                            ),
                            Text(
                              'Stocka updates and expiry reminders will appear here automatically.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    for (final notification in items)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppConstants.spaceSm,
                        ),
                        child: _NotificationCard(
                          notification: notification,
                          hasProduct: notification.productId != null &&
                              controller.findById(
                                    notification.productId!,
                                  ) !=
                                  null,
                          onTap: () => _openTarget(notification),
                          onDismiss: () => controller.dismissNotification(
                            notification.id,
                          ),
                          onMarkRead: () =>
                              controller.markNotificationRead(
                            notification.id,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.hasProduct,
    required this.onTap,
    required this.onDismiss,
    required this.onMarkRead,
  });

  final StockaNotification notification;
  final bool hasProduct;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final VoidCallback onMarkRead;

  (IconData, Color) _iconStyle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (notification.type) {
      StockaNotificationType.productAdded => (
          Icons.add_box_rounded,
          AppColors.inStock,
        ),
      StockaNotificationType.productUpdated => (
          Icons.edit_note_rounded,
          AppColors.primaryBright,
        ),
      StockaNotificationType.productDeleted => (
          Icons.delete_outline_rounded,
          AppColors.outOfStock,
        ),
      StockaNotificationType.stockIn => (
          Icons.south_rounded,
          isDark ? AppColors.inStockDark : AppColors.inStock,
        ),
      StockaNotificationType.stockOut => (
          Icons.north_rounded,
          isDark ? AppColors.lowStockDark : AppColors.lowStock,
        ),
      StockaNotificationType.lowStock => (
          Icons.trending_down_rounded,
          isDark ? AppColors.lowStockDark : AppColors.lowStock,
        ),
      StockaNotificationType.expiryReminder => (
          Icons.hourglass_top_rounded,
          isDark ? AppColors.lowStockDark : AppColors.lowStock,
        ),
      StockaNotificationType.expiresToday => (
          Icons.today_rounded,
          isDark ? AppColors.stockOutDark : AppColors.stockOut,
        ),
      StockaNotificationType.itemExpired => (
          Icons.event_busy_rounded,
          isDark ? AppColors.expiredDark : AppColors.expired,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (iconData, accent) = _iconStyle(context);
    final isReminder = notification.category ==
        StockaNotificationCategory.expiryReminder;
    final tagColor = isReminder
        ? (theme.brightness == Brightness.dark
            ? AppColors.lowStockDark
            : AppColors.lowStock)
        : theme.colorScheme.primary;

    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Icon(iconData, color: accent, size: 22),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: notification.isRead
                            ? FontWeight.w600
                            : FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormatter.relative(notification.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppConstants.spaceSm,
                    right: AppConstants.spaceXs,
                  ),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Dismiss notification',
                onPressed: onDismiss,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            notification.body,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Wrap(
            spacing: AppConstants.spaceSm,
            runSpacing: AppConstants.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceSm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  notification.type.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: tagColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasProduct)
                TextButton.icon(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(
                    isReminder ? 'Review Expiry' : 'View Item',
                  ),
                ),
              if (!notification.isRead)
                TextButton(
                  onPressed: onMarkRead,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Mark read'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
