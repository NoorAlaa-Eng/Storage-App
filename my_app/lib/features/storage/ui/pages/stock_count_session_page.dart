import 'package:flutter/material.dart';

import '../../data/storage_repository.dart';
import '../../models/stock_count_session.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';

class StockCountSessionPage extends StatefulWidget {
  const StockCountSessionPage({
    super.key,
    required this.session,
    required this.items,
    required this.locations,
    required this.onScanBarcode,
    required this.onAddLine,
    required this.onSave,
    required this.onComplete,
    this.readOnly = false,
  });

  final StockCountSession session;
  final List<StorageItem> items;
  final List<StorageLocation> locations;
  final Future<String?> Function() onScanBarcode;
  final Future<StockCountSession> Function(
    String sessionId,
    String itemId,
    String locationId,
  )
  onAddLine;
  final Future<void> Function(StockCountSession session) onSave;
  final Future<StockCountSession> Function(String sessionId) onComplete;
  final bool readOnly;

  @override
  State<StockCountSessionPage> createState() => _StockCountSessionPageState();
}

class _StockCountSessionPageState extends State<StockCountSessionPage> {
  late StockCountSession _session = widget.session;
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemById = {for (final item in widget.items) item.id: item};
    final locationNames = {
      for (final location in widget.locations)
        location.id: locationPath(location, widget.locations),
    };
    final textTheme = Theme.of(context).textTheme;
    final isReadOnly = _session.isCompleted || widget.readOnly;
    return Scaffold(
      appBar: AppBar(
        title: Text(isReadOnly ? 'Completed stock count' : 'Stock count'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(
            _session.locationId == null
                ? 'Entire warehouse'
                : locationNames[_session.locationId] ?? 'Archived location',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '${_session.completedLineCount}/${_session.lines.length} items counted',
            style: textTheme.bodyMedium,
          ),
          if (!isReadOnly) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const Key('add-stock-count-line'),
                  onPressed: _isSaving ? null : () => _addLine(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add item / bin'),
                ),
                OutlinedButton.icon(
                  key: const Key('scan-stock-count-item'),
                  onPressed: _isSaving ? null : () => _scanAndAddLine(context),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan item'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (_session.lines.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No stock is currently recorded in this scope. '
                  'Add an item and bin to count found stock.',
                ),
              ),
            )
          else
            for (final line in _session.lines)
              _buildLine(
                context,
                line,
                itemById[line.itemId]?.name ?? 'Archived item',
                locationNames[line.locationId] ?? 'Archived location',
                isReadOnly,
              ),
          if (!isReadOnly) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('save-stock-count-progress'),
              onPressed: _isSaving ? null : () => _save(context),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save progress'),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('complete-stock-count'),
              onPressed: _isSaving ? null : () => _confirm(context),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Confirm count'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLine(
    BuildContext context,
    StockCountLine line,
    String itemName,
    String locationName,
    bool isReadOnly,
  ) {
    final key = _lineKey(line);
    final controller = _controllers.putIfAbsent(
      key,
      () => TextEditingController(text: line.countedQuantity?.toString() ?? ''),
    );
    final entered = int.tryParse(controller.text);
    final difference = entered == null ? null : entered - line.systemQuantity;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(itemName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 3),
            Text(locationName, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 10),
            Text(
              'System quantity: ${line.systemQuantity}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              key: Key('counted-quantity-${line.itemId}-${line.locationId}'),
              controller: controller,
              enabled: !isReadOnly,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Counted quantity',
                hintText: 'Enter the physical count',
              ),
              onChanged: isReadOnly ? null : (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Text(
              difference == null
                  ? 'Not counted yet'
                  : 'Difference: ${difference > 0 ? '+' : ''}$difference',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: difference == null || difference == 0
                    ? colors.onSurfaceVariant
                    : difference > 0
                    ? colors.primary
                    : colors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addLine(BuildContext context) async {
    final bins = _activeBinsInScope();
    if (bins.isEmpty || widget.items.isEmpty) {
      _showMessage(context, 'Add an active item and bin before counting.');
      return;
    }
    final selection = await showDialog<_CountLineSelection>(
      context: context,
      builder: (context) => _AddCountLineDialog(
        items: widget.items,
        bins: bins,
        locations: widget.locations,
      ),
    );
    if (selection == null || !mounted || !context.mounted) return;
    await _persistLine(context, selection.itemId, selection.locationId);
  }

  Future<void> _scanAndAddLine(BuildContext context) async {
    final bins = _activeBinsInScope();
    if (bins.isEmpty) {
      _showMessage(context, 'Create an active bin location before counting.');
      return;
    }
    final barcode = await widget.onScanBarcode();
    if (barcode == null || !mounted || !context.mounted) return;
    final normalizedBarcode = barcode.trim().toUpperCase();
    final item = widget.items
        .where((value) => value.barcode?.toUpperCase() == normalizedBarcode)
        .firstOrNull;
    if (item == null) {
      _showMessage(context, 'No active item matches that barcode.');
      return;
    }
    final locationId = bins.length == 1
        ? bins.single.id
        : await showDialog<String>(
            context: context,
            builder: (context) =>
                _SelectCountBinDialog(bins: bins, locations: widget.locations),
          );
    if (locationId == null || !mounted || !context.mounted) return;
    await _persistLine(context, item.id, locationId);
  }

  Future<void> _persistLine(
    BuildContext context,
    String itemId,
    String locationId,
  ) async {
    setState(() => _isSaving = true);
    try {
      final updated = await widget.onAddLine(_session.id, itemId, locationId);
      if (mounted && context.mounted) setState(() => _session = updated);
    } on StateError catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } on StoragePersistenceException catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _save(BuildContext context) async {
    final updated = _sessionWithEnteredCounts(context);
    if (updated == null) return;
    setState(() => _isSaving = true);
    try {
      await widget.onSave(updated);
      if (!mounted || !context.mounted) return;
      setState(() => _session = updated);
      _showMessage(context, 'Stock count progress saved.');
    } on StoragePersistenceException catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } on StateError catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirm(BuildContext context) async {
    final updated = _sessionWithEnteredCounts(context);
    if (updated == null) return;
    if (updated.lines.any((line) => line.countedQuantity == null)) {
      _showMessage(context, 'Enter a counted quantity for every item first.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm stock count?'),
        content: const Text(
          'Differences will be recorded as count-correction movements. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep counting'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !context.mounted) return;

    setState(() => _isSaving = true);
    try {
      await widget.onSave(updated);
      final completed = await widget.onComplete(_session.id);
      if (!mounted || !context.mounted) return;
      setState(() => _session = completed);
      Navigator.of(context).pop();
    } on StateError catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } on InsufficientStockException catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } on StoragePersistenceException catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  StockCountSession? _sessionWithEnteredCounts(BuildContext context) {
    final updatedLines = <StockCountLine>[];
    for (final line in _session.lines) {
      final value = _controllers[_lineKey(line)]?.text.trim() ?? '';
      if (value.isEmpty) {
        updatedLines.add(line.copyWith(clearCount: true));
      } else {
        final count = int.tryParse(value);
        if (count == null || count < 0) {
          _showMessage(context, 'Enter a whole number zero or greater.');
          return null;
        }
        updatedLines.add(line.copyWith(countedQuantity: count));
      }
    }
    return _session.copyWith(lines: updatedLines);
  }

  List<StorageLocation> _activeBinsInScope() {
    final locationsById = {
      for (final location in widget.locations) location.id: location,
    };
    return widget.locations.where((location) {
      if (!location.isActive || location.level != LocationLevel.bin) {
        return false;
      }
      if (_session.locationId == null) return true;
      var current = location;
      while (current.parentId != null) {
        if (current.id == _session.locationId) return true;
        final parent = locationsById[current.parentId];
        if (parent == null) return false;
        current = parent;
      }
      return current.id == _session.locationId;
    }).toList();
  }

  String _lineKey(StockCountLine line) => '${line.itemId}:${line.locationId}';
}

class _CountLineSelection {
  const _CountLineSelection(this.itemId, this.locationId);

  final String itemId;
  final String locationId;
}

class _AddCountLineDialog extends StatefulWidget {
  const _AddCountLineDialog({
    required this.items,
    required this.bins,
    required this.locations,
  });

  final List<StorageItem> items;
  final List<StorageLocation> bins;
  final List<StorageLocation> locations;

  @override
  State<_AddCountLineDialog> createState() => _AddCountLineDialogState();
}

class _AddCountLineDialogState extends State<_AddCountLineDialog> {
  late String _itemId = widget.items.first.id;
  late String _locationId = widget.bins.first.id;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add item to count'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            key: const Key('stock-count-item'),
            isExpanded: true,
            initialValue: _itemId,
            decoration: const InputDecoration(labelText: 'Item'),
            items: [
              for (final item in widget.items)
                DropdownMenuItem(value: item.id, child: Text(item.name)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _itemId = value);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('stock-count-bin'),
            isExpanded: true,
            initialValue: _locationId,
            decoration: const InputDecoration(labelText: 'Bin'),
            items: [
              for (final bin in widget.bins)
                DropdownMenuItem(
                  value: bin.id,
                  child: Text(
                    locationPath(bin, widget.locations),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _locationId = value);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('confirm-add-stock-count-line'),
          onPressed: () =>
              Navigator.pop(context, _CountLineSelection(_itemId, _locationId)),
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _SelectCountBinDialog extends StatelessWidget {
  const _SelectCountBinDialog({required this.bins, required this.locations});

  final List<StorageLocation> bins;
  final List<StorageLocation> locations;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose the scanned item bin'),
      content: SizedBox(
        width: 360,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final bin in bins)
              ListTile(
                key: Key('stock-count-bin-choice-${bin.id}'),
                title: Text(
                  locationPath(bin, locations),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => Navigator.pop(context, bin.id),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
