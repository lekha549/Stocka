import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/screen_hero_banner.dart';
import '../../domain/entities/product.dart';
import '../controllers/inventory_controller.dart';
import '../widgets/category_image_card.dart';
import '../widgets/expiry_alert_banner.dart';
import '../widgets/stock_alert_banner.dart';

/// Polished rounded form page for creating or editing an inventory SKU.
class AddEditProductPage extends StatefulWidget {
  const AddEditProductPage({
    super.key,
    required this.controller,
    this.existingProduct,
    this.pickImagePath,
  });

  final InventoryController controller;
  final Product? existingProduct;
  final Future<String?> Function()? pickImagePath;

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
  String? _imagePath;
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
    _category = CategoryCatalog.normalize(
      p?.category ?? AppConstants.categories.first,
    );
    _unit = p?.unit ?? AppConstants.units.first;
    _expiryDate = p?.expiryDate;
    _imagePath = p?.imagePath;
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

    final quantity = int.tryParse(_quantityController.text.trim());
    final reorderLevel = int.tryParse(_reorderController.text.trim());
    final unitPrice =
        double.tryParse(_priceController.text.trim().replaceAll(',', '.'));
    if (quantity == null ||
        quantity < 0 ||
        reorderLevel == null ||
        reorderLevel < 0 ||
        unitPrice == null ||
        unitPrice < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid non-negative quantity, reorder level, and price.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final product = Product(
      id: widget.existingProduct?.id ??
          'prd-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      sku: _skuController.text.trim().toUpperCase(),
      category: _category,
      quantity: quantity,
      reorderLevel: reorderLevel,
      unitPrice: unitPrice,
      unit: _unit,
      supplier: _supplierController.text.trim(),
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
      expiryDate: _expiryDate,
      imagePath: _imagePath,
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

    final messenger = ScaffoldMessenger.of(context);
    final pendingAlert = widget.controller.consumePendingAlertNotice();
    final pendingExpiryAlert =
        widget.controller.consumePendingExpiryAlertNotice();
    Navigator.of(context).pop(saved);
    if (pendingAlert != null) {
      showLowStockAlertSnackBar(
        messenger: messenger,
        alert: pendingAlert,
      );
      return;
    }
    if (pendingExpiryAlert != null) {
      showExpiryAlertSnackBar(
        messenger: messenger,
        alert: pendingExpiryAlert,
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Updated ${saved.name}' : 'Added ${saved.name}',
        ),
      ),
    );
  }

  int? get _expiryDaysRemaining {
    final expiry = _expiryDate;
    if (expiry == null) return null;
    final now = DateTime.now();
    return DateTime(expiry.year, expiry.month, expiry.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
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

  Future<void> _pickImage() async {
    String? path;
    try {
      if (widget.pickImagePath != null) {
        path = await widget.pickImagePath!();
      } else {
        final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 1600,
        );
        path = file?.path;
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the image picker.')),
      );
      return;
    }
    if (path != null && mounted) {
      setState(() => _imagePath = path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveLayout.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.spaceMd,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).pop(),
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
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(_isEditing
                          ? Icons.save_outlined
                          : Icons.check_rounded),
                  label: Text(
                    _isEditing ? 'Save Changes' : 'Create Product',
                  ),
                ),
              ),
            ],
          ),
        ),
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
                      'Add a photo, category, quantity, location, and expiry date to keep your offline catalog accurate.',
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
                      _ImageUploadField(
                        imagePath: _imagePath,
                        onPick: _pickImage,
                        onRemove: () => setState(() => _imagePath = null),
                      ),
                      const SizedBox(height: AppConstants.spaceLg),
                      Divider(
                        height: 1,
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      const SizedBox(height: AppConstants.spaceLg),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 80,
                        decoration: const InputDecoration(
                          labelText: 'Product Name *',
                          hintText: 'e.g. Wireless Barcode Scanner',
                          prefixIcon: Icon(Icons.label_outline_rounded),
                          counterText: '',
                        ),
                        validator: (v) => Validators.requiredText(
                          v,
                          label: 'Product name',
                          maxLength: 80,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _skuController,
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 32,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9._-]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'SKU *',
                          hintText: 'FOD-2040',
                          prefixIcon: Icon(Icons.qr_code_rounded),
                          counterText: '',
                        ),
                        validator: Validators.sku,
                      ),
                      const SizedBox(height: AppConstants.spaceLg),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Category *',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceSm),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cardWidth =
                              (constraints.maxWidth - AppConstants.spaceSm * 2) /
                                  3;
                          return Wrap(
                            spacing: AppConstants.spaceSm,
                            runSpacing: AppConstants.spaceSm,
                            children: [
                              for (final category in CategoryCatalog.items)
                                CategoryImageCard(
                                  category: category,
                                  width: cardWidth,
                                  selected: _category == category.name,
                                  onTap: () => setState(
                                    () => _category = category.name,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(7),
                              ],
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
                              isExpanded: true,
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
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                LengthLimitingTextInputFormatter(12),
                                TextInputFormatter.withFunction((oldValue, newValue) {
                                  final text = newValue.text;
                                  if (text.isEmpty) return newValue;
                                  if ('.'.allMatches(text).length > 1) return oldValue;
                                  final dot = text.indexOf('.');
                                  if (dot != -1 && text.length - dot - 1 > 2) {
                                    return oldValue;
                                  }
                                  return newValue;
                                }),
                              ],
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
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(7),
                              ],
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
                        maxLength: 60,
                        decoration: const InputDecoration(
                          labelText: 'Supplier (optional)',
                          hintText: 'e.g. VoltEdge Supply',
                          prefixIcon: Icon(Icons.local_shipping_outlined),
                          counterText: '',
                        ),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          return Validators.requiredText(
                            trimmed,
                            label: 'Supplier',
                            maxLength: 60,
                          );
                        },
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _locationController,
                        maxLength: 60,
                        decoration: const InputDecoration(
                          labelText: 'Location *',
                          hintText: 'e.g. Aisle A - Bin 4',
                          prefixIcon: Icon(Icons.location_on_outlined),
                          counterText: '',
                        ),
                        validator: (v) => Validators.requiredText(
                          v,
                          label: 'Location',
                          maxLength: 60,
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
                      if (_expiryDaysRemaining != null &&
                          _expiryDaysRemaining! <=
                              widget.controller.expiryWarningDays) ...[
                        const SizedBox(height: AppConstants.spaceSm),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _expiryDaysRemaining! < 0
                                  ? Icons.event_busy_rounded
                                  : Icons.hourglass_top_rounded,
                              size: 18,
                              color: _expiryDaysRemaining! < 0
                                  ? AppColors.expired
                                  : AppColors.lowStock,
                            ),
                            const SizedBox(width: AppConstants.spaceSm),
                            Expanded(
                              child: Text(
                                _expiryDaysRemaining! < 0
                                    ? 'Expiry alert: This item is past its expiry date'
                                    : _expiryDaysRemaining == 0
                                        ? 'Expiry alert: Expires today (within ${widget.controller.expiryWarningDays}-day alert window)'
                                        : 'Expiry alert: Expires in $_expiryDaysRemaining day${_expiryDaysRemaining == 1 ? '' : 's'} (within ${widget.controller.expiryWarningDays}-day alert window)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: _expiryDaysRemaining! < 0
                                          ? AppColors.expired
                                          : AppColors.lowStock,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppConstants.spaceMd),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        maxLength: 200,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          alignLabelWithHint: true,
                          counterText: '',
                        ),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          return Validators.requiredText(
                            trimmed,
                            label: 'Notes',
                            maxLength: 200,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageUploadField extends StatelessWidget {
  const _ImageUploadField({
    required this.imagePath,
    required this.onPick,
    required this.onRemove,
  });

  final String? imagePath;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imagePath != null && imagePath!.isNotEmpty;
    final fileName =
        hasImage ? imagePath!.split(RegExp(r'[/\\]')).last : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Image',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppConstants.spaceSm),
        if (!hasImage)
          Material(
            color: theme.colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              child: Container(
                height: 128,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 32,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      'Upload Product Image',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap to choose a photo from your device',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  child: Image.file(
                    File(imagePath!),
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 72,
                      height: 72,
                      color: theme.colorScheme.primaryContainer,
                      child: Icon(
                        Icons.image_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Image attached',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceXs),
                      Wrap(
                        spacing: AppConstants.spaceSm,
                        children: [
                          TextButton.icon(
                            onPressed: onPick,
                            icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                            label: const Text('Change'),
                          ),
                          TextButton.icon(
                            onPressed: onRemove,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                            ),
                            label: const Text('Remove'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
