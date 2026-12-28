import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';
import '../../../inventory/presentation/pages/notifications_page.dart';
import '../../../splash/presentation/pages/splash_page.dart';

/// Preferences, blue-white theme mode switcher, local storage controls, and brand artwork.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    required this.authController,
  });

  final InventoryController controller;
  final AuthController authController;

  Future<void> _confirmAction({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() action,
    required String doneMessage,
    bool destructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await action();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(doneMessage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ResponsiveContentFrame(
        maxWidth: 760,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            pad,
            AppConstants.spaceSm,
            pad,
            104,
          ),
          children: [
            const AnimatedEntrance(
              child: ScreenHeroBanner(
                assetPath: AppConstants.settingsBrandAsset,
                eyebrow: 'STOCKA STUDIO',
                icon: Icons.palette_rounded,
                title: 'Workspace Settings',
                subtitle:
                    'Customize your blue & white experience and manage offline device data.',
                height: 148,
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Appearance'),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme Mode',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Royal Blue & White light mode or midnight navy dark mode.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('System'),
                                icon: Icon(
                                  Icons.brightness_auto_rounded,
                                  size: 18,
                                ),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Light'),
                                icon: Icon(Icons.light_mode_rounded, size: 18),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                                icon: Icon(Icons.dark_mode_rounded, size: 18),
                              ),
                            ],
                            selected: {controller.themeMode},
                            onSelectionChanged: (selection) =>
                                controller.setThemeMode(selection.first),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 120,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Notifications'),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications_active_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Notification Center'),
                      subtitle: const Text(
                        'Stocka updates and expiry reminders',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          NotificationsPage.open(context, controller),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Offline Data'),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.colorScheme.primaryContainer
                                  : AppColors.softBlueWash,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.restore_rounded,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: const Text('Restore Sample Inventory'),
                          subtitle: const Text(
                            'Replace current records with demo SKUs and activity',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _confirmAction(
                            context: context,
                            title: 'Restore sample data?',
                            message:
                                'Current local items and movements will be replaced with the starter Stocka dataset.',
                            confirmLabel: 'Restore',
                            action: controller.resetDemoData,
                            doneMessage: 'Sample inventory restored',
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.outOfStockBgDark
                                  : AppColors.outOfStockBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.delete_sweep_rounded,
                              color: theme.colorScheme.error,
                            ),
                          ),
                          title: Text(
                            'Clear All Inventory Data',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                          subtitle: const Text(
                            'Delete every SKU and stock movement stored on this device',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _confirmAction(
                            context: context,
                            title: 'Clear all data?',
                            message:
                                'This removes all products and stock history stored locally on this device.',
                            confirmLabel: 'Clear All',
                            destructive: true,
                            action: controller.clearAllData,
                            doneMessage: 'All inventory data cleared',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'About Stocka'),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        const ListTile(
                          leading: AppBrandBadge(size: 38),
                          title: Text(AppStrings.appName),
                          subtitle: Text(AppStrings.appTagline),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.colorScheme.primaryContainer
                                  : AppColors.softBlueWash,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            authController.currentUser?.displayName ??
                                'Signed in',
                          ),
                          subtitle: Text(
                            [
                              if ((authController.currentUser?.email ?? '')
                                  .isNotEmpty)
                                authController.currentUser!.email,
                              if ((authController.currentUser?.phone ?? '')
                                  .isNotEmpty)
                                authController.currentUser!.phone,
                            ].join(' · '),
                          ),
                          trailing: TextButton.icon(
                            onPressed: () => authController.signOut(),
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Sign Out'),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.colorScheme.primaryContainer
                                  : AppColors.softBlueWash,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.play_circle_outline_rounded,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: const Text('Preview Splash Screen'),
                          subtitle: const Text(
                            'Replay the Stocka launch animation',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (routeContext) => SplashPage(
                                isPreview: true,
                                onFinished: () =>
                                    Navigator.of(routeContext).pop(),
                              ),
                            ),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.colorScheme.primaryContainer
                                  : AppColors.softBlueWash,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.architecture_rounded,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: const Text('Architecture'),
                          subtitle: const Text(
                            'Clean Architecture · Domain / Data / Presentation',
                          ),
                          trailing: Chip(
                            label: Text('v${AppConstants.appVersion}'),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
