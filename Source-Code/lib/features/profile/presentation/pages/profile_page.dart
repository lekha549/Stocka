import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../inventory/presentation/controllers/inventory_controller.dart';
import '../../../inventory/presentation/pages/notifications_page.dart';
import '../../../inventory/presentation/pages/stock_management_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../splash/presentation/pages/splash_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.controller,
    required this.authController,
    required this.onOpenSafetyGuide,
  });

  final InventoryController controller;
  final AuthController authController;
  final VoidCallback onOpenSafetyGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pad = ResponsiveLayout.horizontalPadding(context);
    final user = authController.currentUser;
    final displayName = user?.displayName ?? 'Stocka User';
    final initials = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((part) => part.isEmpty ? '' : part[0].toUpperCase())
        .join();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          ThemeModeButton(
            themeMode: controller.themeMode,
            onToggle: controller.toggleThemeMode,
          ),
          const SizedBox(width: AppConstants.spaceSm),
        ],
      ),
      body: ResponsiveContentFrame(
        maxWidth: 760,
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, AppConstants.spaceSm, pad, 104),
          children: [
            AnimatedEntrance(
              child: ScreenHeroBanner(
                assetPath: AppConstants.settingsBrandAsset,
                eyebrow: 'MY ACCOUNT',
                icon: Icons.person_rounded,
                title: displayName,
                subtitle: user?.email ?? 'Offline inventory workspace',
                height: 152,
                trailing: Hero(
                  tag: 'profile-avatar',
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isDark
                          ? theme.colorScheme.primaryContainer
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        initials.isEmpty ? 'S' : initials,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Account Details'),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person_outline_rounded),
                          title: const Text('Full Name'),
                          subtitle: Text(displayName),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Email'),
                          subtitle: Text(
                            (user?.email ?? '').isEmpty
                                ? 'Not provided'
                                : user!.email,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Phone Number'),
                          subtitle: Text(
                            (user?.phone ?? '').isEmpty
                                ? 'Not provided'
                                : user!.phone,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.verified_rounded,
                            color: user != null
                                ? AppColors.inStock
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          title: const Text('Session'),
                          subtitle: Text(
                            user != null ? 'Signed in' : 'Guest',
                          ),
                          trailing: TextButton.icon(
                            onPressed: user == null
                                ? null
                                : () => authController.signOut(),
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Sign Out'),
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
              delayMs: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Workspace'),
                  const SizedBox(height: AppConstants.spaceSm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _ProfileLink(
                          icon: Icons.settings_outlined,
                          title: 'Workspace Settings',
                          subtitle: 'Theme mode and offline data controls',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SettingsPage(
                                controller: controller,
                                authController: authController,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        _ProfileLink(
                          icon: Icons.notifications_active_outlined,
                          title: 'Notifications',
                          subtitle: 'Stocka updates and expiry reminders',
                          onTap: () =>
                              NotificationsPage.open(context, controller),
                        ),
                        const Divider(height: 1),
                        _ProfileLink(
                          icon: Icons.history_rounded,
                          title: 'Transaction History',
                          subtitle: 'Review all stock in and stock out events',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => StockManagementPage(
                                controller: controller,
                                initialTabIndex: 1,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        _ProfileLink(
                          icon: Icons.shield_outlined,
                          title: 'Safety Guide',
                          subtitle: 'Daily checklist and handling guidelines',
                          onTap: onOpenSafetyGuide,
                        ),
                        const Divider(height: 1),
                        _ProfileLink(
                          icon: Icons.play_circle_outline_rounded,
                          title: 'Preview Splash Screen',
                          subtitle: 'Replay the Stocka launch animation',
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            AnimatedEntrance(
              delayMs: 200,
              child: Center(
                child: Text(
                  '${AppStrings.appName} v${AppConstants.appVersion} • ${AppStrings.appTagline}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
