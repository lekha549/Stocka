import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import 'add_edit_product_page.dart';
import 'dashboard_page.dart';
import 'inventory_page.dart';
import 'movements_page.dart';

/// Responsive navigation shell with smooth animated tab transitions.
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

  void _openAddProduct() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditProductPage(controller: widget.controller),
      ),
    );
  }

  void _goToInventory({StockStatus? statusFilter, bool expiredOnly = false}) {
    if (expiredOnly) {
      widget.controller.setExpiredOnly(true);
    } else {
      widget.controller.setStatusFilter(statusFilter);
    }
    setState(() => _selectedIndex = 1);
  }

  Widget _buildActivePage() {
    final controller = widget.controller;
    return switch (_selectedIndex) {
      0 => DashboardPage(
          key: const ValueKey('tab-dashboard'),
          controller: controller,
          onNavigateToInventory: _goToInventory,
          onNavigateToMovements: () => setState(() => _selectedIndex = 2),
        ),
      1 => InventoryPage(
          key: const ValueKey('tab-inventory'),
          controller: controller,
        ),
      2 => MovementsPage(
          key: const ValueKey('tab-movements'),
          controller: controller,
        ),
      _ => SettingsPage(
          key: const ValueKey('tab-settings'),
          controller: controller,
          authController: widget.authController,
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
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: Text(AppStrings.navDashboard),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded),
                  label: Text(AppStrings.navInventory),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.swap_vert_outlined),
                  selectedIcon: Icon(Icons.swap_vert_rounded),
                  label: Text(AppStrings.navMovements),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: Text(AppStrings.navSettings),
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
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: AppStrings.navDashboard,
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: AppStrings.navInventory,
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_vert_outlined),
            selectedIcon: Icon(Icons.swap_vert_rounded),
            label: AppStrings.navMovements,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: AppStrings.navSettings,
          ),
        ],
      ),
    );
  }
}
