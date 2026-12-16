import 'dart:convert';

import 'stock_movement.dart';

class StockBatchBalance {
  const StockBatchBalance({
    required this.itemId,
    required this.locationId,
    required this.batchNumber,
    required this.expiryDate,
    required this.receivedAt,
    required this.quantity,
  });

  final String itemId;
  final String locationId;
  final String? batchNumber;
  final DateTime? expiryDate;
  final DateTime receivedAt;
  final int quantity;

  String get label => batchNumber ?? 'Untracked stock';
}

List<StockBatchBalance> deriveStockBatchBalances(
  Iterable<StockMovement> movements,
) {
  final balances = <String, _MutableBatchBalance>{};
  final orderedMovements = movements.toList()
    ..sort((left, right) => left.createdAt.compareTo(right.createdAt));
  for (final movement in orderedMovements) {
    final batchNumber = movement.batchNumber;
    final expiryDate = movement.expiryDate;
    final receivedAt = movement.batchReceivedAt ?? movement.createdAt;

    void apply(String? locationId, int delta) {
      if (locationId == null || delta == 0) return;
      final key = jsonEncode([
        movement.itemId,
        locationId,
        batchNumber,
        if (batchNumber == null) expiryDate?.toIso8601String(),
      ]);
      final balance = balances.putIfAbsent(
        key,
        () => _MutableBatchBalance(
          itemId: movement.itemId,
          locationId: locationId,
          batchNumber: batchNumber,
          expiryDate: expiryDate,
          receivedAt: receivedAt,
        ),
      );
      balance.quantity += delta;
      balance.expiryDate ??= expiryDate;
      if (receivedAt.isBefore(balance.receivedAt)) {
        balance.receivedAt = receivedAt;
      }
    }

    apply(
      movement.fromLocationId,
      movement.quantityAt(movement.fromLocationId ?? ''),
    );
    apply(
      movement.toLocationId,
      movement.quantityAt(movement.toLocationId ?? ''),
    );
  }

  return balances.values
      .where((balance) => balance.quantity > 0)
      .map(
        (balance) => StockBatchBalance(
          itemId: balance.itemId,
          locationId: balance.locationId,
          batchNumber: balance.batchNumber,
          expiryDate: balance.expiryDate,
          receivedAt: balance.receivedAt,
          quantity: balance.quantity,
        ),
      )
      .toList()
    ..sort(compareStockBatchBalances);
}

int compareStockBatchBalances(StockBatchBalance left, StockBatchBalance right) {
  final expiryComparison = switch ((left.expiryDate, right.expiryDate)) {
    (final leftExpiry?, final rightExpiry?) => leftExpiry.compareTo(
      rightExpiry,
    ),
    (null, null) => 0,
    (null, _) => 1,
    (_, null) => -1,
  };
  if (expiryComparison != 0) return expiryComparison;
  return left.receivedAt.compareTo(right.receivedAt);
}

class _MutableBatchBalance {
  _MutableBatchBalance({
    required this.itemId,
    required this.locationId,
    required this.batchNumber,
    required this.expiryDate,
    required this.receivedAt,
  });

  final String itemId;
  final String locationId;
  final String? batchNumber;
  DateTime? expiryDate;
  DateTime receivedAt;
  int quantity = 0;
}
