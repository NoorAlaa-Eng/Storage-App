import 'package:flutter/material.dart';

import '../../models/stock_batch_balance.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';

class ExpiryTrackingPage extends StatefulWidget {
  const ExpiryTrackingPage({
    super.key,
    required this.batches,
    required this.items,
    required this.locations,
    this.expiringSoonDays = 30,
  });

  final List<StockBatchBalance> batches;
  final List<StorageItem> items;
  final List<StorageLocation> locations;
  final int expiringSoonDays;

  @override
  State<ExpiryTrackingPage> createState() => _ExpiryTrackingPageState();
}

class _ExpiryTrackingPageState extends State<ExpiryTrackingPage> {
  late int _expiringSoonDays = widget.expiringSoonDays;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final cutoff = startOfToday.add(Duration(days: _expiringSoonDays));
    final datedBatches =
        widget.batches
            .where((batch) => batch.expiryDate != null && batch.quantity > 0)
            .toList()
          ..sort((left, right) {
            final expiryOrder = left.expiryDate!.compareTo(right.expiryDate!);
            if (expiryOrder != 0) return expiryOrder;
            return left.receivedAt.compareTo(right.receivedAt);
          });
    final expired = datedBatches
        .where((batch) => _dateOnly(batch.expiryDate!).isBefore(startOfToday))
        .toList();
    final expiringSoon = datedBatches
        .where(
          (batch) =>
              !_dateOnly(batch.expiryDate!).isBefore(startOfToday) &&
              !_dateOnly(batch.expiryDate!).isAfter(cutoff),
        )
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Expiry & batches'),
          actions: [
            PopupMenuButton<int>(
              tooltip: 'Change expiry window',
              initialValue: _expiringSoonDays,
              onSelected: (days) => setState(() => _expiringSoonDays = days),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 7, child: Text('Next 7 days')),
                PopupMenuItem(value: 14, child: Text('Next 14 days')),
                PopupMenuItem(value: 30, child: Text('Next 30 days')),
                PopupMenuItem(value: 60, child: Text('Next 60 days')),
                PopupMenuItem(value: 90, child: Text('Next 90 days')),
              ],
              icon: const Icon(Icons.tune),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Expiring soon (${expiringSoon.length})'),
              Tab(text: 'Expired (${expired.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ExpiryBatchList(
              batches: expiringSoon,
              items: widget.items,
              locations: widget.locations,
              emptyMessage:
                  'No batches expiring in the next $_expiringSoonDays days.',
            ),
            _ExpiryBatchList(
              batches: expired,
              items: widget.items,
              locations: widget.locations,
              expired: true,
              emptyMessage: 'No expired stock batches.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpiryBatchList extends StatelessWidget {
  const _ExpiryBatchList({
    required this.batches,
    required this.items,
    required this.locations,
    required this.emptyMessage,
    this.expired = false,
  });

  final List<StockBatchBalance> batches;
  final List<StorageItem> items;
  final List<StorageLocation> locations;
  final String emptyMessage;
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final itemById = {for (final item in items) item.id: item};
    final locationById = {
      for (final location in locations) location.id: location,
    };

    if (batches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                expired ? Icons.event_available_outlined : Icons.event_outlined,
                size: 44,
                color: colors.primary,
              ),
              const SizedBox(height: 12),
              Text(emptyMessage, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: batches.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final batch = batches[index];
        final item = itemById[batch.itemId];
        final location = locationById[batch.locationId];
        final expiry = batch.expiryDate!;
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: expired
                  ? colors.errorContainer
                  : colors.tertiaryContainer,
              child: Icon(
                expired ? Icons.warning_amber_outlined : Icons.event_outlined,
                color: expired
                    ? colors.onErrorContainer
                    : colors.onTertiaryContainer,
              ),
            ),
            title: Text(item?.name ?? 'Unknown item'),
            subtitle: Text(
              '${batch.label} · ${batch.quantity} '
              '${item?.unitOfMeasure.label ?? 'units'}\n'
              '${location == null ? batch.locationId : locationPath(location, locations)}'
              ' · ${expired ? 'Expired' : 'Expires'} ${_formatDate(expiry)}',
              style: textTheme.bodySmall,
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
