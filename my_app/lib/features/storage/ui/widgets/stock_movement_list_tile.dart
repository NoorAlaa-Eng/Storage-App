import 'package:flutter/material.dart';

import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';

class StockMovementListTile extends StatelessWidget {
  const StockMovementListTile({
    super.key,
    required this.movement,
    required this.itemName,
    required this.locationPaths,
    this.onTap,
  });

  final StockMovement movement;
  final String itemName;
  final Map<String, String> locationPaths;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final locationDescription = _locationDescription();
    final quantityDescription = _quantityDescription();

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colors.secondaryContainer,
          child: Icon(_icon, color: colors.onSecondaryContainer),
        ),
        title: Text(itemName, style: textTheme.titleSmall),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                movement.reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (locationDescription.isNotEmpty)
                Text(
                  locationDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              Text(
                '${_formatDate(movement.createdAt)} · ${movement.createdBy}',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (movement.referenceNumber != null)
                Text(
                  'Ref: ${movement.referenceNumber}',
                  style: textTheme.bodySmall,
                ),
              if (movement.supplierCustomer != null)
                Text(
                  'Party: ${movement.supplierCustomer}',
                  style: textTheme.bodySmall,
                ),
              if (movement.batchNumber != null)
                Text(
                  'Batch: ${movement.batchNumber}',
                  style: textTheme.bodySmall,
                ),
              if (movement.expiryDate != null)
                Text(
                  'Expiry: ${_formatShortDate(movement.expiryDate!)}',
                  style: textTheme.bodySmall,
                ),
              if (movement.note != null)
                Text(
                  movement.note!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(movement.type.label, style: textTheme.labelSmall),
            Text(
              '$quantityDescription ${movement.unit.label}',
              style: textTheme.titleSmall,
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  String _locationDescription() {
    final from = movement.fromLocationId;
    final to = movement.toLocationId;
    final fromPath = from == null ? null : locationPaths[from] ?? from;
    final toPath = to == null ? null : locationPaths[to] ?? to;
    if (fromPath != null && toPath != null) return '$fromPath → $toPath';
    return fromPath ?? toPath ?? '';
  }

  String _quantityDescription() {
    if (movement.type == StockMovementType.transfer) {
      return '${movement.quantity} moved';
    }
    if (movement.type == StockMovementType.outStock ||
        (movement.type == StockMovementType.adjustment &&
            movement.fromLocationId != null)) {
      return '−${movement.quantity}';
    }
    return '+${movement.quantity}';
  }

  IconData get _icon => switch (movement.type) {
    StockMovementType.openingBalance ||
    StockMovementType.inStock => Icons.call_received_outlined,
    StockMovementType.outStock => Icons.call_made_outlined,
    StockMovementType.transfer => Icons.swap_horiz,
    StockMovementType.adjustment => Icons.tune,
  };
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')} '
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';

String _formatShortDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
