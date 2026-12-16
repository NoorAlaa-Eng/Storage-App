import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';
import 'location_picker_sheet.dart';

class StorageItemFormResult {
  const StorageItemFormResult({
    required this.item,
    required this.locationId,
    this.openingStock,
  });

  final StorageItem item;
  final String locationId;
  final int? openingStock;
}

class AddStorageItemSheet extends StatefulWidget {
  const AddStorageItemSheet({
    super.key,
    required this.locations,
    this.initialItem,
    this.initialBarcode,
    this.onScanBarcode,
  });

  final List<StorageLocation> locations;
  final StorageItem? initialItem;
  final String? initialBarcode;
  final Future<String?> Function()? onScanBarcode;

  @override
  State<AddStorageItemSheet> createState() => _AddStorageItemSheetState();
}

class _AddStorageItemSheetState extends State<AddStorageItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _conversionFactorController;
  late final TextEditingController _costPriceController;
  late final TextEditingController _sellingPriceController;
  late final TextEditingController _openingStockController;
  late final TextEditingController _minStockController;
  late final TextEditingController _notesController;
  late String _category;
  late UnitOfMeasure _unit;
  late UnitOfMeasure _baseUnit;
  String? _selectedLocationId;
  String? _photoBase64;
  String? _photoError;
  bool _isPickingPhoto = false;
  bool _showLocationError = false;

  bool get _isEditing => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _skuController = TextEditingController(text: item?.sku ?? '');
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? item?.barcode ?? '',
    );
    _conversionFactorController = TextEditingController(
      text: item?.conversionFactor.toString() ?? '1',
    );
    _costPriceController = TextEditingController(
      text: item?.costPrice.toString() ?? '0',
    );
    _sellingPriceController = TextEditingController(
      text: item?.sellingPrice.toString() ?? '0',
    );
    _openingStockController = TextEditingController(text: '0');
    _minStockController = TextEditingController(
      text: item?.minStock?.toString() ?? '',
    );
    _notesController = TextEditingController(text: item?.notes ?? '');
    _category = item?.category ?? AppConstants.storageCategories.first;
    _unit = item?.unitOfMeasure ?? UnitOfMeasure.piece;
    _baseUnit = item?.baseUnit ?? _unit;
    _selectedLocationId = item?.defaultLocationId;
    _photoBase64 = item?.photoBase64;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _conversionFactorController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _openingStockController.dispose();
    _minStockController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocationId == null) {
      setState(() => _showLocationError = true);
      return;
    }

    final item = StorageItem(
      id: widget.initialItem?.id,
      sku: _skuController.text,
      barcode: _barcodeController.text,
      name: _nameController.text.trim(),
      category: _category,
      defaultLocationId: _selectedLocationId,
      notes: _notesController.text.trim(),
      unitOfMeasure: _unit,
      baseUnit: _baseUnit,
      conversionFactor: double.parse(_conversionFactorController.text.trim()),
      costPrice: double.parse(_costPriceController.text.trim()),
      sellingPrice: double.parse(_sellingPriceController.text.trim()),
      minStock: _minStockController.text.trim().isEmpty
          ? null
          : int.parse(_minStockController.text.trim()),
      photoBase64: _photoBase64,
      isActive: widget.initialItem?.isActive ?? true,
      createdAt: widget.initialItem?.createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
    Navigator.of(context).pop(
      StorageItemFormResult(
        item: item,
        locationId: _selectedLocationId!,
        openingStock: _isEditing
            ? null
            : int.parse(_openingStockController.text.trim()),
      ),
    );
  }

  Future<void> _chooseLocation() async {
    final selected = await showLocationPicker(
      context,
      locations: widget.locations,
      selectedLocationId: _selectedLocationId,
    );
    if (selected != null && mounted) {
      setState(() => _selectedLocationId = selected.id);
    }
  }

  Future<void> _scanBarcode() async {
    final scan = widget.onScanBarcode;
    if (scan == null) return;
    final barcode = await scan();
    if (barcode != null && mounted) {
      setState(() => _barcodeController.text = barcode);
    }
  }

  String? get _selectedLocationPath {
    if (_selectedLocationId == null) return null;
    final selected = widget.locations
        .where((location) => location.id == _selectedLocationId)
        .firstOrNull;
    if (selected == null) return null;
    return locationPath(selected, widget.locations);
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  String? _validatePrice(String? value, String label) {
    final price = double.tryParse(value?.trim() ?? '');
    if (price == null || !price.isFinite || price < 0) {
      return 'Enter a valid $label of 0 or more';
    }
    return null;
  }

  String? _validateNonNegativeInteger(String? value, String label) {
    final quantity = int.tryParse(value?.trim() ?? '');
    if (quantity == null || quantity < 0) {
      return 'Enter a whole number of 0 or more for $label';
    }
    return null;
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() {
      _isPickingPhoto = true;
      _photoError = null;
    });
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 75,
      );
      if (image == null) return;
      final encodedImage = base64Encode(await image.readAsBytes());
      if (!mounted) return;
      setState(() => _photoBase64 = encodedImage);
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _photoError = source == ImageSource.camera
            ? 'Camera access is not available on this device.'
            : 'Could not open the photo gallery.';
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _photoError = 'Photo selection is not supported on this platform.';
      });
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  _isEditing ? 'Edit item' : 'Add an item',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 5),
                Text(
                  _isEditing
                      ? 'Update item details. Stock changes are recorded separately.'
                      : 'Record the item details and its opening stock.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                TextFormField(
                  key: const Key('storage-item-name'),
                  controller: _nameController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Item name'),
                  validator: (value) => _requiredText(value, 'Item name'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('storage-item-sku'),
                  controller: _skuController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'SKU',
                    helperText: 'Leave blank to generate a unique SKU.',
                  ),
                  validator: (value) {
                    final sku = value?.trim() ?? '';
                    if (sku.isEmpty) return null;
                    if (!RegExp(r'^[A-Za-z0-9._-]{3,32}$').hasMatch(sku)) {
                      return 'Use 3–32 letters, numbers, dots, or hyphens';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('storage-item-barcode'),
                        controller: _barcodeController,
                        keyboardType: TextInputType.text,
                        decoration: const InputDecoration(
                          labelText: 'Barcode (optional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      key: const Key('scan-item-barcode'),
                      tooltip: 'Scan barcode',
                      onPressed: widget.onScanBarcode == null
                          ? null
                          : _scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: AppConstants.storageCategories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<UnitOfMeasure>(
                        key: const Key('storage-unit'),
                        initialValue: _unit,
                        decoration: const InputDecoration(labelText: 'Unit'),
                        items: UnitOfMeasure.values
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _unit = value;
                              if (_baseUnit == _unit) {
                                _conversionFactorController.text = '1';
                              }
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<UnitOfMeasure>(
                        initialValue: _baseUnit,
                        decoration: const InputDecoration(
                          labelText: 'Base unit',
                        ),
                        items: UnitOfMeasure.values
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _baseUnit = value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const Key('storage-conversion-factor'),
                  controller: _conversionFactorController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Base units per selected unit',
                    helperText: 'Example: 1 carton = 24 pieces.',
                  ),
                  validator: (value) {
                    final factor = double.tryParse(value?.trim() ?? '');
                    if (factor == null || !factor.isFinite || factor <= 0) {
                      return 'Enter a conversion factor greater than 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('storage-cost-price'),
                        controller: _costPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cost price',
                        ),
                        validator: (value) =>
                            _validatePrice(value, 'cost price'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('storage-selling-price'),
                        controller: _sellingPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Selling price',
                        ),
                        validator: (value) =>
                            _validatePrice(value, 'selling price'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (!_isEditing) ...[
                  TextFormField(
                    key: const Key('storage-opening-stock'),
                    controller: _openingStockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Opening stock (${_unit.label})',
                      helperText: 'Saved as an Opening balance stock movement.',
                    ),
                    validator: (value) =>
                        _validateNonNegativeInteger(value, 'opening stock'),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  key: const Key('storage-min-stock'),
                  controller: _minStockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Minimum stock / reorder level (optional)',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    return _validateNonNegativeInteger(value, 'minimum stock');
                  },
                ),
                const SizedBox(height: 14),
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Preferred bin for new stock',
                    helperText:
                        'Stock can be stored in multiple bins; opening stock '
                        'is assigned to this bin.',
                    errorText: _showLocationError && _selectedLocationId == null
                        ? 'Choose a bin location'
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedLocationPath ?? 'Select a location',
                          key: const Key('selected-storage-location'),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const Key('choose-storage-location'),
                        onPressed: _chooseLocation,
                        child: const Text('Choose'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('storage-item-notes'),
                  controller: _notesController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 18),
                if (_photoBase64 != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      base64Decode(_photoBase64!),
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: _isPickingPhoto ? null : _choosePhoto,
                  icon: _isPickingPhoto
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    _photoBase64 == null ? 'Add photo' : 'Change photo',
                  ),
                ),
                if (_photoBase64 != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _photoBase64 = null),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove photo'),
                  ),
                if (_photoError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _photoError!,
                    style: textTheme.bodySmall?.copyWith(color: colors.error),
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: Text(_isEditing ? 'Save changes' : 'Save item'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
