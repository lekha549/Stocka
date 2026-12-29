import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';
import 'product_image.dart';
import 'stock_alert_banner.dart';

/// Modal bottom sheet allowing quick Stock In / Stock Out adjustments.
class StockAdjustmentSheet extends StatefulWidget {
  const StockAdjustmentSheet({
    super.key,
    required this.product,
    required this.controller,
    this.initialType = MovementType.stockIn,
  });

  final Product product;
  final InventoryController controller;
  final MovementType initialType;

  static Future<bool?> show({
    required BuildContext context,
    required Product product,
    required InventoryController controller,
    MovementType initialType = MovementType.stockIn,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StockAdjustmentSheet(
        product: product,
        controller: controller,
        initialType: initialType,
      ),
    );
  }

  static Future<bool> showAndNotify({
    required BuildContext context,
    required Product product,
    required InventoryController controller,
    MovementType initialType = MovementType.stockIn,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await show(
      context: context,
      product: product,
      controller: controller,
      initialType: initialType,
    );
    if (confirmed != true) return false;

    final pendingAlert = controller.consumePendingAlertNotice();
    if (pendingAlert != null) {
      showLowStockAlertSnackBar(messenger: messenger, alert: pendingAlert);
      return true;
    }

    final updated = controller.findById(product.id);
    final related = controller.movementsForProduct(product.id);
    var message = 'Stock updated for ${product.name}';
    if (updated != null && related.isNotEmpty) {
      final latest = related.first;
      final isIn = latest.type == MovementType.stockIn;
      final sign = isIn ? '+' : '-';
      message =
          '${latest.type.label}: $sign${latest.quantityChanged} ${updated.unit} of ${updated.name} (now ${updated.quantity})';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    return true;
  }

  @override
  State<StockAdjustmentSheet> createState() => _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends State<StockAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController(text: '1');
  final _reasonController = TextEditingController();
  late MovementType _type = widget.initialType;
  bool _submitting = false;
  String? _errorText;

  static const _stockInReasons = [
    'Purchase order',
    'Supplier restock',
    'Customer return',
  ];
  static const _stockOutReasons = [
    'Customer order',
    'Store transfer',
    'Damaged stock',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Enter a valid quantity greater than 0.');
      return;
    }
    final isIn = _type == MovementType.stockIn;
    if (!isIn && amount > widget.product.quantity) {
      setState(() {
        _errorText =
            'Cannot remove $amount ${widget.product.unit}. Only ${widget.product.quantity} available.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final error = await widget.controller.adjustStock(
      productId: widget.product.id,
      type: _type,
      amount: amount,
      reason: _reasonController.text,
    );

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _submitting = false;
        _errorText = error;
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isIn = _type == MovementType.stockIn;
    final parsedAmount = int.tryParse(_amountController.text.trim()) ?? 0;
    final safeAmount = parsedAmount > 0 ? parsedAmount : 0;
    final previewQty = isIn
        ? widget.product.quantity + safeAmount
        : widget.product.quantity - safeAmount;
    final insufficient = previewQty < 0;
    final accent = isIn ? theme.colorScheme.primary : theme.colorScheme.error;
    final reasonSuggestions = isIn ? _stockInReasons : _stockOutReasons;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spaceXl,
        AppConstants.spaceLg,
        AppConstants.spaceXl,
        AppConstants.spaceXl + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              Row(
                children: [
                  ProductImage(
                    product: widget.product,
                    size: 44,
                    hero: false,
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Adjust Stock',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.product.name} · Current: ${widget.product.quantity} ${widget.product.unit}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceLg),
              SegmentedButton<MovementType>(
                segments: const [
                  ButtonSegment(
                    value: MovementType.stockIn,
                    label: Text('Stock In'),
                    icon: Icon(Icons.add_circle_outline_rounded),
                  ),
                  ButtonSegment(
                    value: MovementType.stockOut,
                    label: Text('Stock Out'),
                    icon: Icon(Icons.remove_circle_outline_rounded),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  setState(() {
                    _type = selection.first;
                    _errorText = null;
                  });
                },
              ),
              const SizedBox(height: AppConstants.spaceLg),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(7),
                ],
                onChanged: (_) => setState(() => _errorText = null),
                decoration: InputDecoration(
                  labelText: 'Quantity (${widget.product.unit})',
                  prefixIcon: const Icon(Icons.numbers_rounded),
                ),
                validator: (value) => Validators.positiveInt(value),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceMd,
                  vertical: AppConstants.spaceSm + 2,
                ),
                decoration: BoxDecoration(
                  color: insufficient
                      ? theme.colorScheme.errorContainer.withValues(alpha: 0.6)
                      : accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Row(
                  children: [
                    Icon(
                      insufficient
                          ? Icons.warning_amber_rounded
                          : Icons.balance_rounded,
                      size: 18,
                      color: insufficient
                          ? theme.colorScheme.error
                          : accent,
                    ),
                    const SizedBox(width: AppConstants.spaceSm),
                    Expanded(
                      child: Text(
                        insufficient
                            ? 'Exceeds available stock (${widget.product.quantity} ${widget.product.unit} on hand)'
                            : 'New balance: $previewQty ${widget.product.unit}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: insufficient
                              ? theme.colorScheme.error
                              : accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isIn &&
                  !insufficient &&
                  previewQty <= widget.product.reorderLevel) ...[
                const SizedBox(height: AppConstants.spaceSm),
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active_rounded,
                      size: 16,
                      color: widget.controller.lowStockAlertsEnabled
                          ? AppColors.lowStock
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    Expanded(
                      child: Text(
                        widget.controller.lowStockAlertsEnabled
                            ? 'Low stock alert will trigger (reorder level: ${widget.product.reorderLevel})'
                            : 'Automatic low stock alerts are currently turned off',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: widget.controller.lowStockAlertsEnabled
                              ? AppColors.lowStock
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppConstants.spaceSm),
              Wrap(
                spacing: AppConstants.spaceSm,
                children: [1, 5, 10, 25]
                    .map(
                      (preset) => ActionChip(
                        label: Text(isIn ? '+$preset' : '-$preset'),
                        onPressed: () {
                          setState(() {
                            _amountController.text = '$preset';
                            _errorText = null;
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              TextFormField(
                controller: _reasonController,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Note / Reason (optional)',
                  hintText: 'e.g. Purchase order, customer shipment',
                  prefixIcon: Icon(Icons.notes_rounded),
                  counterText: '',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  if (trimmed.length > 120) {
                    return 'Reason must be 120 characters or fewer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Wrap(
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceXs,
                children: reasonSuggestions
                    .map(
                      (suggestion) => ActionChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(suggestion),
                        onPressed: () {
                          setState(() {
                            _reasonController.text = suggestion;
                            _errorText = null;
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppConstants.spaceMd),
                Container(
                  padding: const EdgeInsets.all(AppConstants.spaceMd),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  ),
                  child: Text(
                    _errorText!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spaceXl),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isIn ? 'Confirm Stock In' : 'Confirm Stock Out',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
