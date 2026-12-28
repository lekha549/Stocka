import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../safety/presentation/pages/safety_guide_page.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/expiry_alert_banner.dart';
import '../widgets/stock_alert_banner.dart';
import 'add_edit_product_page.dart';
import 'alerts_page.dart';
import 'dashboard_page.dart';
import 'inventory_page.dart';
import 'stock_management_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({
    super.key,
    required this.controller,
    required this.authController,
  });

  final InventoryController controller;
  final AuthController authController;

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onInventoryControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onInventoryControllerChanged);
    super.dispose();
  }

  void _onInventoryControllerChanged() {
    final alert = widget.controller.consumePendingAlertNotice();
    final expiryAlert =
        widget.controller.consumePendingExpiryAlertNotice();
    if (alert == null && expiryAlert == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      if (alert != null) {
        showLowStockAlertSnackBar(
          messenger: messenger,
          alert: alert,
          onViewAlerts: () => setState(() => _selectedIndex = 2),
        );
      } else if (expiryAlert != null) {
        showExpiryAlertSnackBar(
          messenger: messenger,
          alert: expiryAlert,
          onViewAlerts: () => setState(() => _selectedIndex = 2),
        );
      }
    });
  }

  void _openAddProduct() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditProductPage(controller: widget.controller),
      ),
    );
  }

  void _openMovements() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StockManagementPage(
          controller: widget.controller,
          initialTabIndex: 1,
        ),
      ),
    );
  }

  void _goToInventory({
    StockStatus? statusFilter,
    bool expiredOnly = false,
    bool expiringSoonOnly = false,
  }) {
    widget.controller.setSelectedCategory('All');
    if (expiredOnly) {
      widget.controller.setExpiredOnly(true);
    } else if (expiringSoonOnly) {
      widget.controller.setExpiringSoonOnly(true);
    } else {
      widget.controller.setStatusFilter(statusFilter);
    }
    setState(() => _selectedIndex = 1);
  }

  Widget _buildActivePage() {
    final controller = widget.controller;
    return switch (_selectedIndex) {
      0 => DashboardPage(
          key: const ValueKey('tab-home'),
          controller: controller,
          onNavigateToInventory: _goToInventory,
          onNavigateToMovements: _openMovements,
          onNavigateToAlerts: () => setState(() => _selectedIndex = 2),
          onNavigateToCategory: (category) {
            widget.controller.clearInventoryFilters();
            widget.controller.setSelectedCategory(category);
            setState(() => _selectedIndex = 1);
          },
        ),
      1 => InventoryPage(
          key: const ValueKey('tab-inventory'),
          controller: controller,
        ),
      2 => AlertsPage(
          key: const ValueKey('tab-alerts'),
          controller: controller,
        ),
      3 => SafetyGuidePage(
          key: const ValueKey('tab-safety'),
          controller: controller,
        ),
      _ => ProfilePage(
          key: const ValueKey('tab-profile'),
          controller: controller,
          authController: widget.authController,
          onOpenSafetyGuide: () => setState(() => _selectedIndex = 3),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final sizeClass = ResponsiveLayout.of(context);
    final useRail = sizeClass != ScreenSizeClass.compact;
    final extendRail = sizeClass == ScreenSizeClass.expanded;

    final animatedBody = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: _buildActivePage(),
    );

    final showFab = _selectedIndex == 0 || _selectedIndex == 1;
    final fab = showFab
        ? FloatingActionButton.extended(
            onPressed: _openAddProduct,
            icon: const Icon(Icons.add_rounded),
            label: const Text(AppStrings.addProduct),
          )
        : null;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final alertCount = widget.controller.summary.alertCount +
            widget.controller.summary.expiringSoonCount;
        final alertIcon = Badge(
          isLabelVisible: alertCount > 0,
          label: Text('$alertCount'),
          child: const Icon(Icons.notifications_outlined),
        );
        final selectedAlertIcon = Badge(
          isLabelVisible: alertCount > 0,
          label: Text('$alertCount'),
          child: const Icon(Icons.notifications_rounded),
        );

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  extended: extendRail,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: FloatingActionButton(
                      heroTag: 'rail_add_fab',
                      tooltip: AppStrings.addProduct,
                      onPressed: _openAddProduct,
                      child: const Icon(Icons.add_rounded),
                    ),
                  ),
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text(AppStrings.navHome),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2_rounded),
                      label: Text(AppStrings.navInventory),
                    ),
                    NavigationRailDestination(
                      icon: alertIcon,
                      selectedIcon: selectedAlertIcon,
                      label: const Text(AppStrings.navAlerts),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.shield_outlined),
                      selectedIcon: Icon(Icons.shield_rounded),
                      label: Text(AppStrings.navSafety),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text(AppStrings.navProfile),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: animatedBody),
              ],
            ),
          );
        }

        return Scaffold(
          body: animatedBody,
          floatingActionButton: fab,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: AppStrings.navHome,
              ),
              const NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: AppStrings.navInventory,
              ),
              NavigationDestination(
                icon: alertIcon,
                selectedIcon: selectedAlertIcon,
                label: AppStrings.navAlerts,
              ),
              const NavigationDestination(
                icon: Icon(Icons.shield_outlined),
                selectedIcon: Icon(Icons.shield_rounded),
                label: AppStrings.navSafety,
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: AppStrings.navProfile,
              ),
            ],
          ),
        );
      },
    );
  }
}
