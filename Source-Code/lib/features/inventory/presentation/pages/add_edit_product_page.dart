import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';

/// Polished rounded form page for creating or editing an inventory SKU.
class AddEditProductPage extends StatefulWidget {
  const AddEditProductPage({
    super.key,
    required this.controller,
    this.existingProduct,
  });

  final InventoryController controller;
  final Product? existingProduct;

  @override
  State<AddEditProductPage> createState() => _AddEditProductPageState();
}

class _AddEditProductPageState extends State<AddEditProductPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _quantityController;
  late final TextEditingController _reorderController;
  late final TextEditingController _priceController;
  late final TextEditingController _supplierController;
  late final TextEditingController _locationController;
  late final TextEditingController _expiryController;
  late final TextEditingController _notesController;

  late String _category;
  late String _unit;
  DateTime? _expiryDate;
  bool _saving = false;

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProduct;
    _nameController = TextEditingController(text: p?.name ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _quantityController = TextEditingController(text: '${p?.quantity ?? 0}');
    _reorderController =
        TextEditingController(text: '${p?.reorderLevel ?? 10}');
    _priceController = TextEditingController(
      text: p != null ? p.unitPrice.toStringAsFixed(2) : '',
    );
    _supplierController = TextEditingController(text: p?.supplier ?? '');
    _locationController = TextEditingController(text: p?.location ?? '');
    _expiryController = TextEditingController(
      text: p?.expiryDate == null ? '' : DateFormatter.shortDate(p!.expiryDate!),
    );
    _notesController = TextEditingController(text: p?.notes ?? '');
    _category = p?.category ?? AppConstants.categories.first;
    _unit = p?.unit ?? AppConstants.units.first;
    _expiryDate = p?.expiryDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _quantityController.dispose();
    _reorderController.dispose();
    _priceController.dispose();
    _supplierController.dispose();
    _locationController.dispose();
    _expiryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final product = Product(
      id: widget.existingProduct?.id ??
          'prd-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      sku: _skuController.text.trim().toUpperCase(),
      category: _category,
      quantity: int.parse(_quantityController.text.trim()),
      reorderLevel: int.parse(_reorderController.text.trim()),
      unitPrice: double.parse(_priceController.text.trim()),
      unit: _unit,
      supplier: _supplierController.text.trim(),
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
      expiryDate: _expiryDate,
      updatedAt: DateTime.now(),
    );

    final saved = await widget.controller.saveProduct(product);
    if (!mounted) return;
    setState(() => _saving = false);

    if (saved == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ?? 'Unable to save product.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Updated ${saved.name}' : 'Added ${saved.name}',
        ),
      ),
    );
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 90)),
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
      helpText: 'Select expiry date',
    );
    if (picked != null && mounted) {
      setState(() {
        _expiryDate = picked;
        _expiryController.text = DateFormatter.shortDate(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: ResponsiveContentFrame(
        maxWidth: 720,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              pad,
              AppConstants.spaceSm,
              pad,
              AppConstants.space2xl,
            ),
            children: [
              AnimatedEntrance(
                child: ScreenHeroBanner(
                  assetPath: AppConstants.dashboardHeroAsset,
                  eyebrow: _isEditing ? 'UPDATE SKU' : 'NEW INVENTORY ITEM',
                  icon: _isEditing
                      ? Icons.edit_note_rounded
                      : Icons.add_box_rounded,
                  title: _isEditing ? 'Edit SKU Details' : 'Create a New SKU',
                  subtitle:
                      'Keep pricing, reorder thresholds, and storage locations accurate offline.',
                  height: 132,
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              AnimatedEntrance(
                delayMs: 80,
                child: AppCard(
                  padding: const EdgeInsets.all(AppConstants.spaceLg),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Product Name *',
                          hintText: 'e.g. Wireless Barcode Scanner',
                          prefixIcon: Icon(Icons.label_outline_rounded),
                        ),
                        validator: (v) =>
                            Validators.requiredText(v, label: 'Product name'),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _skuController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                labelText: 'SKU *',
                                hintText: 'ELC-2040',
                                prefixIcon: Icon(Icons.qr_code_rounded),
                              ),
                              validator: (v) =>
                                  Validators.requiredText(v, label: 'SKU'),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _category,
                              decoration:
                                  const InputDecoration(labelText: 'Category'),
                              items: AppConstants.categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _category = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Quantity *',
                                prefixIcon: Icon(Icons.layers_outlined),
                              ),
                              validator: (v) => Validators.nonNegativeInt(v),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _unit,
                              decoration:
                                  const InputDecoration(labelText: 'Unit'),
                              items: AppConstants.units
                                  .map(
                                    (u) => DropdownMenuItem(
                                      value: u,
                                      child: Text(u),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _unit = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Unit Price (\$) *',
                                hintText: '0.00',
                                prefixIcon: Icon(Icons.attach_money_rounded),
                              ),
                              validator: (v) => Validators.nonNegativeDouble(v),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: TextFormField(
                              controller: _reorderController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Reorder Level *',
                                prefixIcon: Icon(Icons.flag_outlined),
                              ),
                              validator: (v) => Validators.nonNegativeInt(
                                v,
                                label: 'Reorder level',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _supplierController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Supplier (optional)',
                          hintText: 'e.g. VoltEdge Supply',
                          prefixIcon: Icon(Icons.local_shipping_outlined),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Bin / Shelf Location (optional)',
                          hintText: 'e.g. Aisle A · Bin 4',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _expiryController,
                        readOnly: true,
                        onTap: _pickExpiryDate,
                        decoration: InputDecoration(
                          labelText: 'Expiry Date (optional)',
                          hintText: 'Tap to select a date',
                          prefixIcon: const Icon(Icons.event_outlined),
                          suffixIcon: _expiryDate == null
                              ? null
                              : IconButton(
                                  tooltip: 'Clear expiry date',
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () => setState(() {
                                    _expiryDate = null;
                                    _expiryController.clear();
                                  }),
                                ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceXl),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Create Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
