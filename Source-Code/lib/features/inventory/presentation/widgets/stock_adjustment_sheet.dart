import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_movement.dart';
import '../controllers/inventory_controller.dart';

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

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.parse(_amountController.text.trim());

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
              Text(
                'Adjust Stock',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.product.name} · Current: ${widget.product.quantity} ${widget.product.unit}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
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
                decoration: InputDecoration(
                  labelText: 'Quantity (${widget.product.unit})',
                  prefixIcon: const Icon(Icons.numbers_rounded),
                ),
                validator: (value) => Validators.positiveInt(value),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Wrap(
                spacing: AppConstants.spaceSm,
                children: [1, 5, 10, 25]
                    .map(
                      (preset) => ActionChip(
                        label: Text('+$preset'),
                        onPressed: () {
                          _amountController.text = '$preset';
                          setState(() => _errorText = null);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  labelText: 'Note / Reason (optional)',
                  hintText: 'e.g. Purchase order, customer shipment',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                textCapitalization: TextCapitalization.sentences,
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
                        _type == MovementType.stockIn
                            ? 'Confirm Stock In'
                            : 'Confirm Stock Out',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
