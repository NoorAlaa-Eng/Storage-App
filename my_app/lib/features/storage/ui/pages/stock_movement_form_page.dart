import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final bins = _bins;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.recordStockMovement)),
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
                          ? l10n.addActiveItemBeforeRecording
                          : l10n.createActiveBinBeforeRecording,
                      style: textTheme.bodyLarge,
                    ),
                  ),
                )
              else ...[
                DropdownButtonFormField<StockMovementType>(
                  key: const Key('movement-type'),
                  isExpanded: true,
                  initialValue: _type,
                  decoration: InputDecoration(
                    labelText: l10n.filterMovementType,
                  ),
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
                              child: Text(localizedMovementType(l10n, type)),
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
                  isExpanded: true,
                  initialValue: _itemId,
                  decoration: InputDecoration(labelText: l10n.itemLabel),
                  items: widget.items
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text('${item.name} · ${item.sku}'),
                        ),
                      )
                      .toList(),
                  validator: (value) => value == null ? l10n.chooseItem : null,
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
                    isExpanded: true,
                    initialValue: _adjustmentAddsStock,
                    decoration: InputDecoration(
                      labelText: l10n.adjustmentDirection,
                    ),
                    items: [
                      DropdownMenuItem(value: true, child: Text(l10n.addStock)),
                      DropdownMenuItem(
                        value: false,
                        child: Text(l10n.removeStock),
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
                    label: l10n.fromLocation,
                    value: _fromLocationId,
                    bins: bins,
                    onChanged: (value) => _fromLocationId = value,
                  ),
                if (_type == StockMovementType.inStock)
                  _locationField(
                    key: const Key('movement-to-location'),
                    label: l10n.toLocation,
                    value: _toLocationId,
                    bins: bins,
                    onChanged: (value) => _toLocationId = value,
                  ),
                if (_type == StockMovementType.adjustment)
                  _locationField(
                    key: const Key('movement-adjustment-location'),
                    label: l10n.locationLabel,
                    value: _adjustmentLocationId,
                    bins: bins,
                    onChanged: (value) => _adjustmentLocationId = value,
                  ),
                if (_type == StockMovementType.transfer)
                  _locationField(
                    key: const Key('movement-transfer-to'),
                    label: l10n.toLocation,
                    value: _toLocationId,
                    bins: bins,
                    onChanged: (value) => _toLocationId = value,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('movement-quantity'),
                  controller: _quantityController,
                  decoration: InputDecoration(
                    labelText: l10n.quantityLabel,
                    suffixText: _selectedUnitLabel(l10n),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    final quantity = int.tryParse(value ?? '');
                    if (quantity == null || quantity <= 0) {
                      return l10n.quantityGreaterThanZeroError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                if (_type == StockMovementType.adjustment)
                  DropdownButtonFormField<String>(
                    key: const Key('movement-reason'),
                    isExpanded: true,
                    initialValue:
                        stockAdjustmentReasons.contains(_reasonController.text)
                        ? _reasonController.text
                        : stockAdjustmentReasons.first,
                    decoration: InputDecoration(labelText: l10n.reasonLabel),
                    items: stockAdjustmentReasons
                        .map(
                          (reason) => DropdownMenuItem(
                            value: reason,
                            child: Text(_adjustmentReasonLabel(l10n, reason)),
                          ),
                        )
                        .toList(),
                    validator: (value) =>
                        value == null ? l10n.chooseReason : null,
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
                    decoration: InputDecoration(labelText: l10n.reasonLabel),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l10n.enterReason
                        : null,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _referenceController,
                  decoration: InputDecoration(
                    labelText: l10n.referenceOptional,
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
                    decoration: InputDecoration(
                      labelText: l10n.batchLotOptional,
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
                          ? l10n.addExpiryDateOptional
                          : l10n.expiryDateValue(_formatDate(_expiryDate!)),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: l10n.noteOptional,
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
                  label: Text(_saving ? l10n.savingLabel : l10n.saveMovement),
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
        validator: (selected) => selected == null
            ? context.l10n.chooseField(label.toLowerCase())
            : null,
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
    final l10n = context.l10n;
    return DropdownButtonFormField<String?>(
      key: const Key('movement-party'),
      initialValue: _partyId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.partyTypeOptional(localizedPartyType(l10n, partyType)),
        helperText: parties.isEmpty ? l10n.addContactsFromMovements : null,
      ),
      items: [
        DropdownMenuItem<String?>(value: null, child: Text(l10n.noneOption)),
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
    final l10n = context.l10n;
    final batches = _availableBatches;
    if (batches.isEmpty) {
      return Text(
        l10n.noStockBatchesAvailable,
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
      decoration: InputDecoration(
        labelText: l10n.batchToUse,
        helperText: l10n.batchSuggestionHelper,
      ),
      items: [
        for (var index = 0; index < batches.length; index++)
          DropdownMenuItem(
            value: index,
            child: Text(
              _batchLabel(batches[index], l10n),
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
      _showError(context.l10n.noStockBatchesAvailable);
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
      _showError(
        error.message?.toString() ?? context.l10n.checkMovementDetails,
      );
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

  String _selectedUnitLabel(AppLocalizations l10n) {
    final item = widget.items.where((item) => item.id == _itemId).firstOrNull;
    return item == null ? '' : localizedUnit(l10n, item.unitOfMeasure);
  }

  String _adjustmentReasonLabel(AppLocalizations l10n, String reason) =>
      switch (reason) {
        'damaged' => l10n.adjustDamaged,
        'expired' => l10n.adjustExpired,
        'lost' => l10n.adjustLost,
        'found' => l10n.adjustFound,
        'count correction' => l10n.adjustCountCorrection,
        _ => _capitalize(reason),
      };

  String _batchLabel(StockBatchBalance batch, AppLocalizations l10n) {
    final expiry = batch.expiryDate == null
        ? l10n.noExpiry
        : l10n.expiryShort(_formatDate(batch.expiryDate!));
    return l10n.batchOptionLabel(batch.label, batch.quantity, expiry);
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

IconData _iconForType(StockMovementType type) => switch (type) {
  StockMovementType.openingBalance ||
  StockMovementType.inStock => Icons.call_received_outlined,
  StockMovementType.outStock => Icons.call_made_outlined,
  StockMovementType.transfer => Icons.swap_horiz,
  StockMovementType.adjustment => Icons.tune,
};
