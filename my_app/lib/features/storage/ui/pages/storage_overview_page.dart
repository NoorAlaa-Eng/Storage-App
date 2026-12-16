import 'package:flutter/material.dart';

import '../../../auth/models/app_user.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../models/stock_batch_balance.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';
import '../../services/local_alert_service.dart';
import '../widgets/storage_category_style.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/storage_empty_state.dart';
import '../widgets/storage_item_card.dart';
import '../widgets/storage_summary_card.dart';

class StorageOverviewPage extends StatelessWidget {
  const StorageOverviewPage({
    super.key,
    required this.items,
    this.movements = const [],
    this.batchBalances = const [],
    this.expiryWarningDays = 30,
    required this.role,
    required this.onLogout,
    required this.onOpenActivity,
    required this.onOpenStorage,
    required this.onOpenItem,
    this.onOpenSettings,
    this.onAdd,
    this.onEdit,
    this.onDelete,
    this.onManageUsers,
    this.onReceiveStock,
    this.onOpenExpiry,
  });

  final List<StorageItem> items;
  final List<StockMovement> movements;
  final List<StockBatchBalance> batchBalances;
  final int expiryWarningDays;
  final UserRole role;
  final VoidCallback onLogout;
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenStorage;
  final ValueChanged<StorageItem> onOpenItem;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onAdd;
  final VoidCallback? onManageUsers;
  final ValueChanged<StorageItem>? onEdit;
  final ValueChanged<StorageItem>? onDelete;
  final ValueChanged<StorageItem>? onReceiveStock;
  final VoidCallback? onOpenExpiry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalUnits = items.fold<int>(
      0,
      (total, item) => total + item.currentStock,
    );
    final totalStockValue = items.fold<double>(
      0,
      (total, item) => total + item.stockValue,
    );
    final alertCounts = DashboardAlertCounts.calculate(
      items: items,
      batches: batchBalances,
      expiringSoonDays: expiryWarningDays,
    );
    final lowStockItems = items.where((item) => item.isLowStock).toList()
      ..sort((left, right) => left.currentStock.compareTo(right.currentStock));
    final now = DateTime.now();
    final todayMovements = movements.where((movement) {
      final localTime = movement.createdAt.toLocal();
      return localTime.year == now.year &&
          localTime.month == now.month &&
          localTime.day == now.day;
    });
    final todayInCount = todayMovements
        .where(
          (movement) =>
              movement.type == StockMovementType.inStock ||
              movement.type == StockMovementType.openingBalance,
        )
        .length;
    final todayOutCount = todayMovements
        .where((movement) => movement.type == StockMovementType.outStock)
        .length;
    final recentMovements = movements.toList()
      ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
    final categoryCounts = <String, int>{};
    final locationCounts = <String, int>{};
    for (final item in items) {
      categoryCounts.update(
        item.category,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      for (final entry in item.stockByLocation.entries) {
        if (entry.value <= 0) continue;
        final path = item.locationPaths[entry.key] ?? entry.key;
        locationCounts.update(
          path,
          (quantity) => quantity + entry.value,
          ifAbsent: () => entry.value,
        );
      }
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
      children: [
        BrandHeader(
          role: role,
          onAdd: onAdd,
          onLogout: onLogout,
          onOpenActivity: onOpenActivity,
          onOpenSettings: onOpenSettings,
          onManageUsers: onManageUsers,
        ),
        const SizedBox(height: 28),
        Text(l10n.overviewTitle, style: textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(l10n.overviewSubtitle, style: textTheme.bodyLarge),
        if (items.isEmpty && onAdd != null) ...[
          const SizedBox(height: 16),
          StorageEmptyState(hasItems: false, onAdd: onAdd),
        ],
        const SizedBox(height: 24),
        _DashboardMetricGrid(
          cards: [
            StorageSummaryCard(
              label: l10n.metricItems,
              value: '${items.length}',
              icon: Icons.widgets_outlined,
            ),
            StorageSummaryCard(
              label: l10n.metricTotalUnits,
              value: '$totalUnits',
              icon: Icons.layers_outlined,
            ),
            StorageSummaryCard(
              label: l10n.metricStockValue,
              value: totalStockValue.toStringAsFixed(2),
              icon: Icons.account_balance_wallet_outlined,
            ),
            StorageSummaryCard(
              label: l10n.metricLowStock,
              value: '${alertCounts.lowStockItems}',
              icon: Icons.warning_amber_outlined,
            ),
            StorageSummaryCard(
              label: l10n.metricExpiringSoon,
              value: '${alertCounts.expiringSoonBatches}',
              icon: Icons.event_outlined,
            ),
            StorageSummaryCard(
              label: l10n.metricTodayIn,
              value: '$todayInCount',
              icon: Icons.call_received_outlined,
            ),
            StorageSummaryCard(
              label: l10n.metricTodayOut,
              value: '$todayOutCount',
              icon: Icons.call_made_outlined,
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (alertCounts.expiringSoonBatches > 0 && onOpenExpiry != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onOpenExpiry,
              icon: const Icon(Icons.event_note_outlined),
              label: Text(l10n.reviewExpiryAlerts),
            ),
          ),
        if (items.isNotEmpty) ...[
          if (lowStockItems.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.lowStockHeading,
                    style: textTheme.titleLarge,
                  ),
                ),
                Text(
                  l10n.lowStockItemCount(lowStockItems.length),
                  style: textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in lowStockItems)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.errorContainer,
                    child: Icon(
                      Icons.warning_amber_outlined,
                      color: colors.onErrorContainer,
                    ),
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    l10n.lowStockSubtitle(
                      item.currentStock,
                      localizedUnit(l10n, item.unitOfMeasure),
                      item.minStock ?? 0,
                    ),
                  ),
                  trailing: onReceiveStock == null
                      ? null
                      : SizedBox(
                          width: 96,
                          child: FilledButton.tonal(
                            key: Key('receive-low-stock-${item.id}'),
                            onPressed: () => onReceiveStock!(item),
                            child: Text(l10n.receive),
                          ),
                        ),
                ),
              ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: Text(l10n.recentlyAdded, style: textTheme.titleLarge),
              ),
              TextButton(onPressed: onOpenStorage, child: Text(l10n.seeAll)),
            ],
          ),
          const SizedBox(height: 8),
          ...items
              .take(3)
              .map(
                (item) => StorageItemCard(
                  item: item,
                  onTap: () => onOpenItem(item),
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ),
          const SizedBox(height: 12),
          _BreakdownCard(
            title: l10n.byCategory,
            emptyText: l10n.byCategoryEmpty,
            isEmpty: categoryCounts.isEmpty,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: categoryCounts.entries.map((entry) {
                final style = StorageCategoryStyle.forCategory(
                  entry.key,
                  colors,
                );
                return Chip(
                  avatar: Icon(style.icon, size: 18, color: style.accentColor),
                  label: Text(
                    l10n.categoryChip(
                      localizedCategory(l10n, entry.key),
                      entry.value,
                    ),
                  ),
                  backgroundColor: style.softColor,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _BreakdownCard(
            title: l10n.byLocation,
            emptyText: l10n.byLocationEmpty,
            isEmpty: locationCounts.isEmpty,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: locationCounts.entries.map((entry) {
                return Chip(
                  avatar: Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  label: Text(l10n.locationChip(entry.key, entry.value)),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          MovementTrendChart(movements: movements),
          const SizedBox(height: 12),
          CategoryStockValueChart(items: items),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(l10n.recentMovements, style: textTheme.titleLarge),
              ),
              TextButton(
                onPressed: onOpenStorage,
                child: Text(l10n.inventoryLabel),
              ),
            ],
          ),
          if (recentMovements.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  l10n.recentMovementsEmpty,
                  style: textTheme.bodySmall,
                ),
              ),
            )
          else
            for (final movement in recentMovements.take(5))
              _RecentMovementTile(
                movement: movement,
                item: items
                    .where((item) => item.id == movement.itemId)
                    .firstOrNull,
                onTap: () {
                  final item = items
                      .where((item) => item.id == movement.itemId)
                      .firstOrNull;
                  if (item != null) onOpenItem(item);
                },
              ),
        ],
      ],
    );
  }
}

class _DashboardMetricGrid extends StatelessWidget {
  const _DashboardMetricGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.35;
      final columns = largeText || constraints.maxWidth < 720 ? 2 : 3;
      final gap = 8.0;
      final cardWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final card in cards) SizedBox(width: cardWidth, child: card),
        ],
      );
    },
  );
}

class _RecentMovementTile extends StatelessWidget {
  const _RecentMovementTile({
    required this.movement,
    required this.item,
    required this.onTap,
  });

  final StockMovement movement;
  final StorageItem? item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isOut =
        movement.type == StockMovementType.outStock ||
        (movement.type == StockMovementType.adjustment &&
            movement.fromLocationId != null);
    final quantity = isOut ? '−${movement.quantity}' : '+${movement.quantity}';
    final localTime = movement.createdAt.toLocal();
    final timestamp =
        '${localTime.year.toString().padLeft(4, '0')}-'
        '${localTime.month.toString().padLeft(2, '0')}-'
        '${localTime.day.toString().padLeft(2, '0')} '
        '${localTime.hour.toString().padLeft(2, '0')}:'
        '${localTime.minute.toString().padLeft(2, '0')}';
    return Card(
      child: ListTile(
        onTap: item == null ? null : onTap,
        leading: Icon(
          isOut ? Icons.call_made_outlined : Icons.call_received_outlined,
          color: isOut ? colors.error : colors.primary,
        ),
        title: Text(item?.name ?? l10n.archivedItem),
        subtitle: Text(
          '${localizedMovementType(l10n, movement.type)} · '
          '${movement.reason} · $timestamp',
        ),
        trailing: Text(
          '$quantity ${localizedUnit(l10n, movement.unit)}',
          style: textTheme.labelLarge,
        ),
        isThreeLine: false,
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.emptyText,
    required this.child,
    required this.isEmpty,
  });

  final String title;
  final String emptyText;
  final Widget child;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 10),
            if (isEmpty) Text(emptyText, style: textTheme.bodySmall) else child,
          ],
        ),
      ),
    );
  }
}
