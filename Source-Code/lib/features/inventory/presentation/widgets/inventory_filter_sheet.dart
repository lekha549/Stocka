import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';

class InventoryFilterSheet extends StatefulWidget {
  const InventoryFilterSheet({
    super.key,
    required this.controller,
  });

  final InventoryController controller;

  static Future<bool?> show(
    BuildContext context,
    InventoryController controller,
  ) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => InventoryFilterSheet(controller: controller),
    );
  }

  @override
  State<InventoryFilterSheet> createState() => _InventoryFilterSheetState();
}

class _InventoryFilterSheetState extends State<InventoryFilterSheet> {
  late String _category;
  StockStatus? _status;
  bool _expiredOnly = false;
  bool _expiringSoonOnly = false;

  @override
  void initState() {
    super.initState();
    _category = widget.controller.selectedCategory;
    _status = widget.controller.statusFilter;
    _expiredOnly = widget.controller.expiredOnly;
    _expiringSoonOnly = widget.controller.expiringSoonOnly;
  }

  void _apply() {
    widget.controller.setSelectedCategory(_category);
    if (_expiredOnly) {
      widget.controller.setExpiredOnly(true);
    } else if (_expiringSoonOnly) {
      widget.controller.setExpiringSoonOnly(true);
    } else {
      widget.controller.setStatusFilter(_status);
    }
    Navigator.of(context).pop(true);
  }

  void _resetDraft() {
    setState(() {
      _category = 'All';
      _status = null;
      _expiredOnly = false;
      _expiringSoonOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ['All', ...AppConstants.categories];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppConstants.spaceLg,
          0,
          AppConstants.spaceLg,
          MediaQuery.of(context).viewInsets.bottom + AppConstants.spaceLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Search & Filters',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: _resetDraft,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Text(
              'Category',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Wrap(
              spacing: AppConstants.spaceSm,
              runSpacing: AppConstants.spaceSm,
              children: [
                for (final category in categories)
                  FilterChip(
                    avatar: category == 'All'
                        ? const Icon(Icons.apps_rounded, size: 16)
                        : Icon(
                            CategoryCatalog.iconFor(category),
                            size: 16,
                          ),
                    label: Text(category),
                    selected: _category == category,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceLg),
            Text(
              'Stock Status',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Wrap(
              spacing: AppConstants.spaceSm,
              runSpacing: AppConstants.spaceSm,
              children: [
                FilterChip(
                  label: const Text('All Status'),
                  selected:
                      _status == null && !_expiredOnly && !_expiringSoonOnly,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _status = null;
                    _expiredOnly = false;
                    _expiringSoonOnly = false;
                  }),
                ),
                for (final status in StockStatus.values)
                  FilterChip(
                    label: Text(status.label),
                    selected: _status == status &&
                        !_expiredOnly &&
                        !_expiringSoonOnly,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _status = status;
                      _expiredOnly = false;
                      _expiringSoonOnly = false;
                    }),
                  ),
                FilterChip(
                  label: const Text('Expired'),
                  selected: _expiredOnly,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _expiredOnly = true;
                    _expiringSoonOnly = false;
                    _status = null;
                  }),
                ),
                FilterChip(
                  label: const Text('Expiring Soon'),
                  selected: _expiringSoonOnly,
                  showCheckmark: false,
                  onSelected: (_) => setState(() {
                    _expiringSoonOnly = true;
                    _expiredOnly = false;
                    _status = null;
                  }),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceXl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _apply,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
