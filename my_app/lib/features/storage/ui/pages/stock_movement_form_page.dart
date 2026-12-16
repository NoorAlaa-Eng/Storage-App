import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/storage_repository.dart';
import '../../models/stock_batch_balance.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_party.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';

class StockMovementFormPage extends StatefulWidget {
  const StockMovementFormPage({
    super.key,
    required this.items,
    required this.locations,
    required this.parties,
    required this.batchBalances,
    required this.createdBy,
    required this.onSave,
    this.initialType = StockMovementType.inStock,
    this.initialItemId,
  });

  final List<StorageItem> items;
  final List<StorageLocation> locations;
  final List<StorageParty> parties;
  final List<StockBatchBalance> batchBalances;
  final String createdBy;
  final Future<void> Function(StockMovement movement) onSave;
  final StockMovementType initialType;
  final String? initialItemId;

  @override
  State<StockMovementFormPage> createState() => _StockMovementFormPageState();
}

class _StockMovementFormPageState extends State<StockMovementFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  final _referenceController = TextEditingController();
  final _batchController = TextEditingController();
  final _noteController = TextEditingController();
  late StockMovementType _type;
  late String? _itemId;
  String? _fromLocationId;
  String? _toLocationId;
  String? _adjustmentLocationId;
  bool _adjustmentAddsStock = true;
  String? _partyId;
  int _selectedBatchIndex = 0;
  DateTime? _expiryDate;
  bool _saving = false;

  List<StorageLocation> get _bins {
    final activeIds = widget.locations
        .where((location) => location.isActive)
        .map((location) => location.id)
        .toSet();
    return widget.locations
        .where(
          (location) =>
              location.level == LocationLevel.bin &&
              location.isActive &&
              _hasActiveAncestors(location, widget.locations, activeIds),
        )
        .toList()
      ..sort(
        (left, right) => locationPath(
          left,
          widget.locations,
        ).compareTo(locationPath(right, widget.locations)),
      );
  }

  @override
  void initState() {
    super.initState();
    _type = widget.initialType == StockMovementType.openingBalance
        ? StockMovementType.inStock
        : widget.initialType;
    _itemId = widget.initialItemId ?? widget.items.firstOrNull?.id;
    _reasonController.text = _defaultReason(_type);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    _referenceController.dispose();
    _batchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _usesBatchSelection =>
      _type == StockMovementType.outStock ||
      _type == StockMovementType.transfer ||
      (_type == StockMovementType.adjustment && !_adjustmentAddsStock);

  String? get _batchLocationId => switch (_type) {
    StockMovementType.outStock || StockMovementType.transfer => _fromLocationId,
    StockMovementType.adjustment =>
      _adjustmentAddsStock ? null : _adjustmentLocationId,
    StockMovementType.inStock || StockMovementType.openingBalance => null,
  };

  List<StockBatchBalance> get _availableBatches {
    final itemId = _itemId;
    final locationId = _batchLocationId;
    if (itemId == null || locationId == null) return const [];
    return widget.batchBalances
        .where(
          (batch) => batch.itemId == itemId && batch.locationId == locationId,
        )
        .toList()
      ..sort(compareStockBatchBalances);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bins = _bins;

    return Scaffold(
      appBar: AppBar(title: const Text('Record stock movement')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.items.isEmpty || bins.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      widget.items.isEmpty
                          ? 'Add an active item before recording stock.'
                          : 'Create an active bin location before recording stock.',
                      style: textTheme.bodyLarge,
                    ),
                  ),
                )
              else ...[
                DropdownButtonFormField<StockMovementType>(
                  key: const Key('movement-type'),
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Movement type'),
                  items:
                      const [
                            StockMovementType.inStock,
                            StockMovementType.outStock,
                            StockMovementType.transfer,
                            StockMovementType.adjustment,
                          ]
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type.label),
                            ),
                          )
                          .toList(),
                  onChanged: _saving
                      ? null
                      : (type) {
                          if (type == null) return;
                          setState(() {
                            _type = type;
                            _partyId = null;
                            _selectedBatchIndex = 0;
                            _reasonController.text = _defaultReason(type);
                          });
                        },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const Key('movement-item'),
                  initialValue: _itemId,
                  decoration: const InputDecoration(labelText: 'Item'),
                  items: widget.items
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text('${item.name} · ${item.sku}'),
                        ),
                      )
                      .toList(),
                  validator: (value) =>
                      value == null ? 'Choose an item.' : null,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                          _itemId = value;
                          _selectedBatchIndex = 0;
                        }),
                ),
                const SizedBox(height: 12),
                if (_type == StockMovementType.adjustment)
                  DropdownButtonFormField<bool>(
                    key: const Key('adjustment-direction'),
                    initialValue: _adjustmentAddsStock,
                    decoration: const InputDecoration(
                      labelText: 'Adjustment direction',
                    ),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Add stock')),
                      DropdownMenuItem(
                        value: false,
                        child: Text('Remove stock'),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _adjustmentAddsStock = value;
                                _selectedBatchIndex = 0;
                              });
                            }
                          },
                  ),
                if (_type == StockMovementType.outStock ||
                    _type == StockMovementType.transfer)
                  _locationField(
                    key: const Key('movement-from-location'),
                    label: 'From location',
                    value: _fromLocationId,
                    bins: bins,
                    onChanged: (value) => _fromLocationId = value,
                  ),
                if (_type == StockMovementType.inStock)
                  _locationField(
                    key: const Key('movement-to-location'),
                    label: 'To location',
                    value: _toLocationId,
                    bins: bins,
                    onChanged: (value) => _toLocationId = value,
                  ),
                if (_type == StockMovementType.adjustment)
                  _locationField(
                    key: const Key('movement-adjustment-location'),
                    label: 'Location',
                    value: _adjustmentLocationId,
                    bins: bins,
                    onChanged: (value) => _adjustmentLocationId = value,
                  ),
                if (_type == StockMovementType.transfer)
                  _locationField(
                    key: const Key('movement-transfer-to'),
                    label: 'To location',
                    value: _toLocationId,
                    bins: bins,
                    onChanged: (value) => _toLocationId = value,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('movement-quantity'),
                  controller: _quantityController,
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    suffixText:
                        widget.items
                            .where((item) => item.id == _itemId)
                            .firstOrNull
                            ?.unitOfMeasure
                            .label ??
                        '',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    final quantity = int.tryParse(value ?? '');
                    if (quantity == null || quantity <= 0) {
                      return 'Enter a quantity greater than zero.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                if (_type == StockMovementType.adjustment)
                  DropdownButtonFormField<String>(
                    key: const Key('movement-reason'),
                    initialValue:
                        stockAdjustmentReasons.contains(_reasonController.text)
                        ? _reasonController.text
                        : stockAdjustmentReasons.first,
                    decoration: const InputDecoration(labelText: 'Reason'),
                    items: stockAdjustmentReasons
                        .map(
                          (reason) => DropdownMenuItem(
                            value: reason,
                            child: Text(_capitalize(reason)),
                          ),
                        )
                        .toList(),
                    validator: (value) =>
                        value == null ? 'Choose a reason.' : null,
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              _reasonController.text = value;
                            }
                          },
                  )
                else
                  TextFormField(
                    key: const Key('movement-reason'),
                    controller: _reasonController,
                    decoration: const InputDecoration(labelText: 'Reason'),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a reason.'
                        : null,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _referenceController,
                  decoration: const InputDecoration(
                    labelText: 'Reference number (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                if (_type == StockMovementType.inStock ||
                    _type == StockMovementType.outStock) ...[
                  _partyField(),
                  const SizedBox(height: 12),
                ],
                if (_usesBatchSelection) ...[
                  _batchField(),
                  const SizedBox(height: 12),
                ] else ...[
                  TextFormField(
                    key: const Key('movement-batch-number'),
                    controller: _batchController,
                    decoration: const InputDecoration(
                      labelText: 'Batch / lot number (optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (!_usesBatchSelection) ...[
                  OutlinedButton.icon(
                    key: const Key('movement-expiry-date'),
                    onPressed: _saving ? null : _selectExpiryDate,
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      _expiryDate == null
                          ? 'Add expiry date (optional)'
                          : 'Expiry date: ${_formatDate(_expiryDate!)}',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    alignLabelWithHint: true,
                  ),
                  minLines: 2,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('save-movement'),
                  onPressed: _saving || widget.items.isEmpty || bins.isEmpty
                      ? null
                      : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(_iconForType(_type)),
                  label: Text(_saving ? 'Saving…' : 'Save movement'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationField({
    required Key key,
    required String label,
    required String? value,
    required List<StorageLocation> bins,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: key,
        initialValue: bins.any((bin) => bin.id == value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: bins
            .map(
              (bin) => DropdownMenuItem(
                value: bin.id,
                child: Text(
                  locationPath(bin, widget.locations),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        validator: (selected) =>
            selected == null ? 'Choose a ${label.toLowerCase()}.' : null,
        onChanged: _saving
            ? null
            : (selected) => setState(() {
                _selectedBatchIndex = 0;
                onChanged(selected);
              }),
      ),
    );
  }

  Widget _partyField() {
    final partyType = _type == StockMovementType.inStock
        ? StoragePartyType.supplier
        : StoragePartyType.customer;
    final parties = widget.parties
        .where((party) => party.type == partyType && party.isActive)
        .toList();
    return DropdownButtonFormField<String?>(
      key: const Key('movement-party'),
      initialValue: _partyId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: '${partyType.label} (optional)',
        helperText: parties.isEmpty
            ? 'Add contacts from the Movements tab.'
            : null,
      ),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('None')),
        for (final party in parties)
          DropdownMenuItem<String?>(
            value: party.id,
            child: Text(party.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: _saving ? null : (value) => setState(() => _partyId = value),
    );
  }

  Widget _batchField() {
    final batches = _availableBatches;
    if (batches.isEmpty) {
      return Text(
        'No stock batches are available in the selected location.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      );
    }
    final selectedIndex = _selectedBatchIndex < batches.length
        ? _selectedBatchIndex
        : 0;
    return DropdownButtonFormField<int>(
      key: ValueKey('movement-batch-selection-$_itemId-$_batchLocationId'),
      initialValue: selectedIndex,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Batch to use',
        helperText: 'Suggested in FEFO order, then FIFO.',
      ),
      items: [
        for (var index = 0; index < batches.length; index++)
          DropdownMenuItem(
            value: index,
            child: Text(
              _batchLabel(batches[index]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: _saving
          ? null
          : (value) {
              if (value != null) {
                setState(() => _selectedBatchIndex = value);
              }
            },
    );
  }

  Future<void> _selectExpiryDate() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? today,
      firstDate: DateTime(1900),
      lastDate: DateTime(today.year + 20),
    );
    if (selected != null) setState(() => _expiryDate = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final item = widget.items.firstWhere(
      (storedItem) => storedItem.id == _itemId,
    );
    final batches = _availableBatches;
    final selectedBatch = _usesBatchSelection && batches.isNotEmpty
        ? batches[_selectedBatchIndex.clamp(0, batches.length - 1)]
        : null;
    if (_usesBatchSelection && selectedBatch == null) {
      _showError('No stock batches are available in the selected location.');
      return;
    }
    final quantity = int.parse(_quantityController.text);
    final fromLocationId = switch (_type) {
      StockMovementType.outStock => _fromLocationId,
      StockMovementType.transfer => _fromLocationId,
      StockMovementType.adjustment =>
        _adjustmentAddsStock ? null : _adjustmentLocationId,
      StockMovementType.openingBalance || StockMovementType.inStock => null,
    };
    final toLocationId = switch (_type) {
      StockMovementType.inStock => _toLocationId,
      StockMovementType.transfer => _toLocationId,
      StockMovementType.adjustment =>
        _adjustmentAddsStock ? _adjustmentLocationId : null,
      StockMovementType.openingBalance || StockMovementType.outStock => null,
    };
    final movement = StockMovement(
      itemId: item.id,
      fromLocationId: fromLocationId,
      toLocationId: toLocationId,
      type: _type,
      quantity: quantity,
      unit: item.unitOfMeasure,
      reason: _reasonController.text,
      referenceNumber: _referenceController.text,
      supplierCustomer: widget.parties
          .where((party) => party.id == _partyId)
          .firstOrNull
          ?.name,
      partyId: _partyId,
      batchNumber: selectedBatch?.batchNumber ?? _batchController.text,
      batchReceivedAt: selectedBatch?.receivedAt,
      expiryDate: selectedBatch?.expiryDate ?? _expiryDate,
      note: _noteController.text,
      createdBy: widget.createdBy,
    );

    setState(() => _saving = true);
    try {
      await widget.onSave(movement);
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      Navigator.of(context).pop();
    } on InsufficientStockException catch (error) {
      _showError(error.message);
    } on StoragePersistenceException catch (error) {
      _showError(error.message);
    } on ArgumentError catch (error) {
      _showError(error.message?.toString() ?? 'Check the movement details.');
    } on StateError catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

bool _hasActiveAncestors(
  StorageLocation location,
  Iterable<StorageLocation> locations,
  Set<String> activeLocationIds,
) {
  var parentId = location.parentId;
  while (parentId != null) {
    if (!activeLocationIds.contains(parentId)) return false;
    final parent = locations.firstWhere(
      (candidate) => candidate.id == parentId,
    );
    parentId = parent.parentId;
  }
  return true;
}

String _defaultReason(StockMovementType type) => switch (type) {
  StockMovementType.openingBalance => 'Opening balance',
  StockMovementType.inStock => 'Supplier receipt',
  StockMovementType.outStock => 'Customer order',
  StockMovementType.transfer => 'Internal transfer',
  StockMovementType.adjustment => stockAdjustmentReasons.first,
};

String _capitalize(String value) =>
    '${value[0].toUpperCase()}${value.substring(1)}';

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String _batchLabel(StockBatchBalance batch) {
  final expiry = batch.expiryDate == null
      ? 'no expiry'
      : 'exp ${_formatDate(batch.expiryDate!)}';
  return '${batch.label} · ${batch.quantity} · $expiry';
}

IconData _iconForType(StockMovementType type) => switch (type) {
  StockMovementType.openingBalance ||
  StockMovementType.inStock => Icons.call_received_outlined,
  StockMovementType.outStock => Icons.call_made_outlined,
  StockMovementType.transfer => Icons.swap_horiz,
  StockMovementType.adjustment => Icons.tune,
};
