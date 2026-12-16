import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';
import '../../state/storage_controller.dart';
import '../widgets/storage_category_style.dart';
import '../widgets/storage_item_card.dart';
import '../widgets/item_label_actions.dart';
import '../widgets/stock_movement_list_tile.dart';

class StorageItemDetailsPage extends ConsumerWidget {
  const StorageItemDetailsPage({
    super.key,
    required this.itemId,
    this.onEdit,
    this.onQuantityChanged,
    this.onAddStock,
    this.onRecordMovement,
  });

  final String itemId;
  final ValueChanged<StorageItem>? onEdit;
  final Future<void> Function(StorageItem item, String locationId, int delta)?
  onQuantityChanged;
  final Future<void> Function(StorageItem item)? onAddStock;
  final void Function(StorageItem item, StockMovementType type)?
  onRecordMovement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final storageState = ref.watch(storageControllerProvider);

    return storageState.when(
      data: (state) {
        StorageItem? item;
        for (final storedItem in state.items) {
          if (storedItem.id == itemId) {
            item = storedItem;
            break;
          }
        }
        final selectedItem = item;
        if (selectedItem == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.itemNotFound,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(l10n.backToStorage),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return _buildDetails(context, selectedItem, state.movements);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 44,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.itemLoadError,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l10n.backToStorage),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    StorageItem item,
    List<StockMovement> movements,
  ) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final categoryStyle = StorageCategoryStyle.forCategory(
      item.category,
      colors,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.itemDetailsTitle),
        actions: onEdit == null
            ? null
            : [
                IconButton(
                  tooltip: l10n.editItemTooltip(item.name),
                  onPressed: () => onEdit!(item),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        children: [
          Center(
            child: Hero(
              tag: StorageItemCard.heroTag(item),
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: categoryStyle.softColor,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  categoryStyle.icon,
                  color: categoryStyle.accentColor,
                  size: 48,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              item.name,
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(
                categoryStyle.icon,
                size: 18,
                color: categoryStyle.accentColor,
              ),
              label: Text(localizedCategory(l10n, item.category)),
              backgroundColor: categoryStyle.softColor,
            ),
          ),
          if (item.isLowStock) ...[
            const SizedBox(height: 4),
            Center(
              child: Chip(
                avatar: Icon(
                  Icons.warning_amber_outlined,
                  size: 18,
                  color: colors.onErrorContainer,
                ),
                label: Text(l10n.itemLowStock),
                backgroundColor: colors.errorContainer,
                labelStyle: textTheme.labelMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(l10n.currentStock, style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    '${item.currentStock} '
                    '${localizedUnit(l10n, item.unitOfMeasure)}',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall,
                  ),
                  if (item.minStock != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.reorderAt(item.minStock!),
                      style: textTheme.bodySmall,
                    ),
                  ],
                  if (onAddStock != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('add-stock-location'),
                        onPressed: () => unawaited(onAddStock!(item)),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: Text(l10n.addStockAtLocation),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.stockByLocation,
                      style: textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (item.stockByLocation.isEmpty)
                    Text(
                      l10n.noStockMovementsForItem,
                      style: textTheme.bodySmall,
                    )
                  else
                    for (final entry
                        in item.stockByLocation.entries.toList()..sort(
                          (left, right) => (item.locationPaths[left.key] ?? '')
                              .compareTo(item.locationPaths[right.key] ?? ''),
                        ))
                      _LocationQuantityRow(
                        key: ValueKey('item-location-${entry.key}'),
                        path: item.locationPaths[entry.key] ?? entry.key,
                        quantity: entry.value,
                        unit: localizedUnit(l10n, item.unitOfMeasure),
                        onAdjust: onQuantityChanged == null
                            ? null
                            : (delta) =>
                                  onQuantityChanged!(item, entry.key, delta),
                      ),
                ],
              ),
            ),
          ),
          if (onRecordMovement != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.recordMovement, style: textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MovementAction(
                          label: l10n.receive,
                          type: StockMovementType.inStock,
                          item: item,
                          onPressed: onRecordMovement!,
                        ),
                        _MovementAction(
                          label: l10n.issue,
                          type: StockMovementType.outStock,
                          item: item,
                          onPressed: onRecordMovement!,
                        ),
                        _MovementAction(
                          label: l10n.transfer,
                          type: StockMovementType.transfer,
                          item: item,
                          onPressed: onRecordMovement!,
                        ),
                        _MovementAction(
                          label: l10n.adjust,
                          type: StockMovementType.adjustment,
                          item: item,
                          onPressed: onRecordMovement!,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.movementHistory, style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (movements
                      .where((movement) => movement.itemId == item.id)
                      .isEmpty)
                    Text(l10n.noMovementsForItem, style: textTheme.bodySmall)
                  else
                    for (final movement in movements.where(
                      (movement) => movement.itemId == item.id,
                    ))
                      StockMovementListTile(
                        key: ValueKey('item-movement-${movement.id}'),
                        movement: movement,
                        itemName: item.name,
                        locationPaths: item.locationPaths,
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (item.photoBase64 != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(
                base64Decode(item.photoBase64!),
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 14),
          ],
          _DetailRow(
            icon: Icons.qr_code_2,
            label: l10n.skuLabel,
            value: item.sku,
          ),
          if (item.barcode != null)
            _DetailRow(
              icon: Icons.barcode_reader,
              label: l10n.barcodeLabel,
              value: item.barcode!,
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.itemLabel, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(l10n.itemLabelSubtitle, style: textTheme.bodySmall),
                  const SizedBox(height: 10),
                  ItemLabelActions(item: item),
                ],
              ),
            ),
          ),
          _DetailRow(
            icon: Icons.straighten_outlined,
            label: l10n.unitOfMeasureLabel,
            value: localizedUnit(l10n, item.unitOfMeasure),
          ),
          _DetailRow(
            icon: Icons.sync_alt,
            label: l10n.unitConversionLabel,
            value: l10n.unitConversionValue(
              localizedUnit(l10n, item.unitOfMeasure),
              item.conversionFactor.toString(),
              localizedUnit(l10n, item.baseUnit),
            ),
          ),
          _DetailRow(
            icon: Icons.payments_outlined,
            label: l10n.costPriceLabel,
            value: item.costPrice.toStringAsFixed(2),
          ),
          _DetailRow(
            icon: Icons.sell_outlined,
            label: l10n.sellingPriceLabel,
            value: item.sellingPrice.toStringAsFixed(2),
          ),
          _DetailRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.currentStockValue,
            value: item.stockValue.toStringAsFixed(2),
          ),
          const SizedBox(height: 14),
          if (item.notes.isNotEmpty)
            _DetailRow(
              icon: Icons.notes_outlined,
              label: l10n.notesLabel,
              value: item.notes,
            ),
          if (onEdit != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => onEdit!(item),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.editItemTitle),
            ),
          ],
        ],
      ),
    );
  }
}

class _MovementAction extends StatelessWidget {
  const _MovementAction({
    required this.label,
    required this.type,
    required this.item,
    required this.onPressed,
  });

  final String label;
  final StockMovementType type;
  final StorageItem item;
  final void Function(StorageItem item, StockMovementType type)? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () => onPressed?.call(item, type),
      child: Text(label),
    );
  }
}

class _LocationQuantityRow extends StatelessWidget {
  const _LocationQuantityRow({
    super.key,
    required this.path,
    required this.quantity,
    required this.unit,
    this.onAdjust,
  });

  final String path;
  final int quantity;
  final String unit;
  final ValueChanged<int>? onAdjust;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(path, style: textTheme.bodyMedium),
                Text('$quantity $unit', style: textTheme.bodySmall),
              ],
            ),
          ),
          if (onAdjust != null) ...[
            IconButton(
              tooltip: l10n.decreaseStockAt(path),
              onPressed: quantity > 0 ? () => onAdjust!(-1) : null,
              icon: const Icon(Icons.remove_circle_outline),
              color: colors.primary,
            ),
            IconButton(
              tooltip: l10n.increaseStockAt(path),
              onPressed: () => onAdjust!(1),
              icon: const Icon(Icons.add_circle_outline),
              color: colors.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: ListTile(
        leading: Icon(icon, color: colors.primary),
        title: Text(label, style: textTheme.labelMedium),
        subtitle: Text(value, style: textTheme.bodyMedium),
      ),
    );
  }
}
