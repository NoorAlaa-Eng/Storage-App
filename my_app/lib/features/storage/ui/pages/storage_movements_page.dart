import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';
import '../widgets/stock_movement_list_tile.dart';

class StorageMovementsPage extends StatefulWidget {
  const StorageMovementsPage({
    super.key,
    required this.items,
    required this.movements,
    required this.locations,
    required this.onAddMovement,
    required this.onRefresh,
    required this.onOpenItem,
    required this.onScanBarcode,
    required this.onManageParties,
    required this.onOpenExpiry,
    this.canRecordMovements = true,
    this.canScanItems = true,
    this.canManageContacts = true,
  });

  final List<StorageItem> items;
  final List<StockMovement> movements;
  final List<StorageLocation> locations;
  final ValueChanged<StockMovementType> onAddMovement;
  final Future<void> Function() onRefresh;
  final ValueChanged<StorageItem> onOpenItem;
  final VoidCallback onScanBarcode;
  final VoidCallback onManageParties;
  final VoidCallback onOpenExpiry;
  final bool canRecordMovements;
  final bool canScanItems;
  final bool canManageContacts;

  @override
  State<StorageMovementsPage> createState() => _StorageMovementsPageState();
}

class _StorageMovementsPageState extends State<StorageMovementsPage> {
  StockMovementType? _type;
  String? _itemId;
  String? _locationId;
  DateTimeRange? _dateRange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final activeFilters = [
      if (_type != null) localizedMovementType(l10n, _type!),
      if (_itemId != null) l10n.itemLabel,
      if (_locationId != null) l10n.locationLabel,
      if (_dateRange != null) l10n.dateLabel,
    ];
    final filteredMovements = _filteredMovements();
    final itemById = {for (final item in widget.items) item.id: item};
    final locationPaths = {
      for (final location in widget.locations)
        location.id: locationPath(location, widget.locations),
    };

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        key: const Key('movements-list'),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(l10n.stockMovementsTitle, style: textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(l10n.stockMovementsSubtitle, style: textTheme.bodyMedium),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.canRecordMovements) ...[
                _ActionButton(
                  label: l10n.receive,
                  icon: Icons.call_received_outlined,
                  onPressed: () =>
                      widget.onAddMovement(StockMovementType.inStock),
                ),
                _ActionButton(
                  label: l10n.issue,
                  icon: Icons.call_made_outlined,
                  onPressed: () =>
                      widget.onAddMovement(StockMovementType.outStock),
                ),
                _ActionButton(
                  label: l10n.transfer,
                  icon: Icons.swap_horiz,
                  onPressed: () =>
                      widget.onAddMovement(StockMovementType.transfer),
                ),
                _ActionButton(
                  label: l10n.adjustmentLabel,
                  icon: Icons.tune,
                  onPressed: () =>
                      widget.onAddMovement(StockMovementType.adjustment),
                ),
              ],
              if (widget.canScanItems)
                _ActionButton(
                  label: l10n.scanBarcode,
                  icon: Icons.qr_code_scanner,
                  onPressed: widget.onScanBarcode,
                ),
              if (widget.canManageContacts)
                _ActionButton(
                  label: l10n.suppliersCustomers,
                  icon: Icons.people_outline,
                  onPressed: widget.onManageParties,
                ),
              _ActionButton(
                label: l10n.expiryTitle,
                icon: Icons.event_outlined,
                onPressed: widget.onOpenExpiry,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: ExpansionTile(
              key: const Key('movement-filter-panel'),
              title: Text(
                activeFilters.isEmpty
                    ? l10n.filtersTitle
                    : l10n.filtersActive(activeFilters.join(', ')),
              ),
              leading: const Icon(Icons.filter_list),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                _MovementFilterDropdown<StockMovementType?>(
                  label: l10n.filterMovementType,
                  value: _type,
                  values: [
                    _FilterOption<StockMovementType?>(
                      label: l10n.allTypes,
                      value: null,
                    ),
                    for (final type in StockMovementType.values)
                      _FilterOption(
                        value: type,
                        label: localizedMovementType(l10n, type),
                      ),
                  ],
                  onChanged: (value) => setState(() => _type = value),
                ),
                const SizedBox(height: 8),
                _MovementFilterDropdown<String?>(
                  label: l10n.itemLabel,
                  value: _itemId,
                  values: [
                    _FilterOption<String?>(label: l10n.allItems, value: null),
                    for (final item in widget.items)
                      _FilterOption(value: item.id, label: item.name),
                  ],
                  onChanged: (value) => setState(() => _itemId = value),
                ),
                const SizedBox(height: 8),
                _MovementFilterDropdown<String?>(
                  label: l10n.locationLabel,
                  value: _locationId,
                  values: [
                    _FilterOption<String?>(
                      label: l10n.allLocations,
                      value: null,
                    ),
                    for (final location in widget.locations.where(
                      (location) => location.level == LocationLevel.bin,
                    ))
                      _FilterOption(
                        value: location.id,
                        label:
                            '${locationPath(location, widget.locations)}'
                            '${location.isActive ? '' : l10n.archivedSuffix}',
                      ),
                  ],
                  onChanged: (value) => setState(() => _locationId = value),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('movement-date-filter'),
                      onPressed: _selectDateRange,
                      icon: const Icon(Icons.date_range_outlined),
                      label: Text(
                        _dateRange == null
                            ? l10n.dateRange
                            : '${_formatDate(_dateRange!.start)} – '
                                  '${_formatDate(_dateRange!.end)}',
                      ),
                    ),
                    if (activeFilters.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() {
                          _type = null;
                          _itemId = null;
                          _locationId = null;
                          _dateRange = null;
                        }),
                        child: Text(l10n.clearFilters),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(l10n.historyHeading, style: textTheme.titleLarge),
              ),
              IconButton(
                tooltip: l10n.refreshMovements,
                onPressed: widget.onRefresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (filteredMovements.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.swap_horiz,
                      size: 40,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.movements.isEmpty
                          ? l10n.noStockMovementsYet
                          : l10n.noMovementsMatchFilters,
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.movements.isEmpty
                          ? l10n.noStockMovementsBody
                          : l10n.noMovementsMatchBody,
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final movement in filteredMovements)
              StockMovementListTile(
                key: ValueKey('movement-${movement.id}'),
                movement: movement,
                itemName: itemById[movement.itemId]?.name ?? l10n.archivedItem,
                locationPaths: locationPaths,
                onTap: itemById[movement.itemId] == null
                    ? null
                    : () => widget.onOpenItem(itemById[movement.itemId]!),
              ),
        ],
      ),
    );
  }

  List<StockMovement> _filteredMovements() {
    final range = _dateRange;
    final start = range == null
        ? null
        : DateTime(range.start.year, range.start.month, range.start.day);
    final endExclusive = range == null
        ? null
        : DateTime(range.end.year, range.end.month, range.end.day + 1);
    return widget.movements.where((movement) {
      if (_type != null && movement.type != _type) return false;
      if (_itemId != null && movement.itemId != _itemId) return false;
      if (_locationId != null &&
          movement.fromLocationId != _locationId &&
          movement.toLocationId != _locationId) {
        return false;
      }
      if (start != null && movement.createdAt.isBefore(start)) return false;
      if (endExclusive != null && !movement.createdAt.isBefore(endExclusive)) {
        return false;
      }
      return true;
    }).toList()..sort(
      (left, right) => right.createdAt.compareTo(left.createdAt),
    );
  }

  Future<void> _selectDateRange() async {
    final today = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 20),
      lastDate: DateTime(today.year + 1),
      initialDateRange: _dateRange,
    );
    if (selected != null) setState(() => _dateRange = selected);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class _FilterOption<T> {
  const _FilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

class _MovementFilterDropdown<T> extends StatelessWidget {
  const _MovementFilterDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<_FilterOption<T>> values;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      key: ValueKey('filter-$label-${value ?? 'all'}'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: values
          .map(
            (option) => DropdownMenuItem<T>(
              value: option.value,
              child: Text(option.label, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
