import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/theme_mode_button.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/stock_movement_tile.dart';

/// Full chronological log of stock-in and stock-out adjustments.
class MovementsPage extends StatelessWidget {
  const MovementsPage({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  @override
  Widget build(BuildContext context) {
    final movements = controller.filteredMovements;
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Activity'),
        actions: [
          ThemeModeButton(
            themeMode: controller.themeMode,
            onToggle: controller.toggleThemeMode,
          ),
          const SizedBox(width: AppConstants.spaceSm),
        ],
      ),
      body: ResponsiveContentFrame(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                pad,
                AppConstants.spaceXs,
                pad,
                AppConstants.spaceMd,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'all', label: Text('All')),
                    ButtonSegment(
                      value: 'in',
                      label: Text('Stock In'),
                      icon: Icon(Icons.arrow_downward_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: 'out',
                      label: Text('Stock Out'),
                      icon: Icon(Icons.arrow_upward_rounded, size: 16),
                    ),
                  ],
                  selected: {
                    switch (controller.movementFilter) {
                      MovementType.stockIn => 'in',
                      MovementType.stockOut => 'out',
                      null => 'all',
                    },
                  },
                  onSelectionChanged: (selection) {
                    final next = switch (selection.first) {
                      'in' => MovementType.stockIn,
                      'out' => MovementType.stockOut,
                      _ => null,
                    };
                    controller.setMovementFilter(next);
                  },
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: movements.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.swap_vert_rounded,
                      title: 'No stock movements found',
                      message:
                          'Adjustments you record on products appear here with timestamps and notes.',
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        pad,
                        AppConstants.spaceMd,
                        pad,
                        96,
                      ),
                      itemCount: movements.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppConstants.spaceSm),
                      itemBuilder: (context, index) =>
                          StockMovementTile(movement: movements[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
