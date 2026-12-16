import '../models/stock_batch_balance.dart';
import '../models/stock_movement.dart';
import '../models/storage_item.dart';
import '../models/storage_location.dart';

enum WarehouseReportType {
  stockByItem,
  stockByLocation,
  stockValue,
  movements,
  slowMoving,
  lowStock,
  expiring,
}

extension WarehouseReportTypeLabel on WarehouseReportType {
  String get label => switch (this) {
    WarehouseReportType.stockByItem => 'Current stock by item',
    WarehouseReportType.stockByLocation => 'Current stock by location',
    WarehouseReportType.stockValue => 'Stock value by category',
    WarehouseReportType.movements => 'Movements by date range',
    WarehouseReportType.slowMoving => 'Slow-moving and dead stock',
    WarehouseReportType.lowStock => 'Low stock',
    WarehouseReportType.expiring => 'Expiring stock',
  };
}

class WarehouseReportData {
  const WarehouseReportData({
    required this.type,
    required this.title,
    required this.headers,
    required this.rows,
    required this.generatedAt,
  });

  final WarehouseReportType type;
  final String title;
  final List<String> headers;
  final List<List<Object?>> rows;
  final DateTime generatedAt;
}

class WarehouseReportService {
  WarehouseReportData buildReport({
    required WarehouseReportType type,
    required List<StorageItem> items,
    required List<StockMovement> movements,
    required List<StorageLocation> locations,
    required List<StockBatchBalance> batchBalances,
    DateTime? startDate,
    DateTime? endDate,
    int slowMovingDays = 90,
    int expiryWindowDays = 30,
    DateTime? now,
  }) {
    final generatedAt = (now ?? DateTime.now()).toLocal();
    final rows = switch (type) {
      WarehouseReportType.stockByItem => _stockByItem(items),
      WarehouseReportType.stockByLocation => _stockByLocation(items),
      WarehouseReportType.stockValue => _stockValue(items),
      WarehouseReportType.movements => _movements(
        items,
        movements,
        locations,
        startDate: startDate,
        endDate: endDate,
      ),
      WarehouseReportType.slowMoving => _slowMoving(
        items,
        movements,
        generatedAt: generatedAt,
        days: slowMovingDays,
      ),
      WarehouseReportType.lowStock => _lowStock(items),
      WarehouseReportType.expiring => _expiring(
        items,
        batchBalances,
        locations,
        generatedAt: generatedAt,
        windowDays: expiryWindowDays,
      ),
    };
    return WarehouseReportData(
      type: type,
      title: type.label,
      headers: _headers(type),
      rows: rows,
      generatedAt: generatedAt,
    );
  }

  List<String> _headers(WarehouseReportType type) => switch (type) {
    WarehouseReportType.stockByItem => [
      'SKU',
      'Item',
      'Category',
      'Quantity',
      'Unit',
      'Cost per unit',
      'Stock value',
    ],
    WarehouseReportType.stockByLocation => [
      'SKU',
      'Item',
      'Location',
      'Quantity',
      'Unit',
      'Stock value',
    ],
    WarehouseReportType.stockValue => [
      'Category',
      'Item count',
      'Total units',
      'Stock value',
    ],
    WarehouseReportType.movements => [
      'Date',
      'Type',
      'SKU',
      'Item',
      'Quantity',
      'Unit',
      'From location',
      'To location',
      'Reference',
      'Created by',
    ],
    WarehouseReportType.slowMoving => [
      'SKU',
      'Item',
      'Category',
      'Current stock',
      'Unit',
      'Last OUT',
      'Days since OUT',
      'Stock value',
    ],
    WarehouseReportType.lowStock => [
      'SKU',
      'Item',
      'Category',
      'Current stock',
      'Reorder level',
      'Shortage',
      'Unit',
      'Locations',
    ],
    WarehouseReportType.expiring => [
      'SKU',
      'Item',
      'Batch / lot',
      'Expiry date',
      'Days remaining',
      'Quantity',
      'Unit',
      'Location',
    ],
  };

  List<List<Object?>> _stockByItem(List<StorageItem> items) {
    final sortedItems = items.toList()
      ..sort(
        (left, right) =>
            left.name.toLowerCase().compareTo(right.name.toLowerCase()),
      );
    return [
      for (final item in sortedItems)
        [
          item.sku,
          item.name,
          item.category,
          item.currentStock,
          item.unitOfMeasure.label,
          item.costPrice,
          item.stockValue,
        ],
    ];
  }

  List<List<Object?>> _stockByLocation(List<StorageItem> items) {
    final rows = <List<Object?>>[];
    final sortedItems = items.toList()
      ..sort(
        (left, right) =>
            left.name.toLowerCase().compareTo(right.name.toLowerCase()),
      );
    for (final item in sortedItems) {
      final stock =
          item.stockByLocation.entries
              .where((entry) => entry.value > 0)
              .toList()
            ..sort((left, right) {
              final leftName = item.locationPaths[left.key] ?? left.key;
              final rightName = item.locationPaths[right.key] ?? right.key;
              return leftName.toLowerCase().compareTo(rightName.toLowerCase());
            });
      for (final entry in stock) {
        rows.add([
          item.sku,
          item.name,
          item.locationPaths[entry.key] ?? entry.key,
          entry.value,
          item.unitOfMeasure.label,
          entry.value * item.costPrice,
        ]);
      }
    }
    return rows;
  }

  List<List<Object?>> _stockValue(List<StorageItem> items) {
    final totals = <String, _CategoryTotal>{};
    for (final item in items) {
      final total = totals.putIfAbsent(item.category, _CategoryTotal.new);
      total.itemCount++;
      total.units += item.currentStock;
      total.value += item.stockValue;
    }
    final categories = totals.keys.toList()..sort();
    return [
      for (final category in categories)
        [
          category,
          totals[category]!.itemCount,
          totals[category]!.units,
          totals[category]!.value,
        ],
    ];
  }

  List<List<Object?>> _movements(
    List<StorageItem> items,
    List<StockMovement> movements,
    List<StorageLocation> locations, {
    required DateTime? startDate,
    required DateTime? endDate,
  }) {
    final start = startDate == null ? null : _startOfDay(startDate);
    final endExclusive = endDate == null
        ? null
        : _startOfDay(endDate).add(const Duration(days: 1));
    if (start != null &&
        endExclusive != null &&
        !start.isBefore(endExclusive)) {
      throw ArgumentError('The start date must not be after the end date.');
    }
    final itemById = {for (final item in items) item.id: item};
    final locationById = {
      for (final location in locations) location.id: location,
    };
    final sortedMovements =
        movements.where((movement) {
            final localDate = movement.createdAt.toLocal();
            return (start == null || !localDate.isBefore(start)) &&
                (endExclusive == null || localDate.isBefore(endExclusive));
          }).toList()
          ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
    return [
      for (final movement in sortedMovements)
        [
          _dateTime(movement.createdAt),
          movement.type.label,
          itemById[movement.itemId]?.sku ?? '',
          itemById[movement.itemId]?.name ?? movement.itemId,
          movement.quantity,
          movement.unit.label,
          _locationName(movement.fromLocationId, locationById),
          _locationName(movement.toLocationId, locationById),
          movement.referenceNumber ?? '',
          movement.createdBy,
        ],
    ];
  }

  List<List<Object?>> _slowMoving(
    List<StorageItem> items,
    List<StockMovement> movements, {
    required DateTime generatedAt,
    required int days,
  }) {
    if (days < 1) throw ArgumentError.value(days, 'days');
    final cutoff = generatedAt.subtract(Duration(days: days));
    final lastOutByItem = <String, DateTime>{};
    for (final movement in movements) {
      if (movement.type != StockMovementType.outStock) continue;
      final lastOut = movement.createdAt.toLocal();
      final current = lastOutByItem[movement.itemId];
      if (current == null || lastOut.isAfter(current)) {
        lastOutByItem[movement.itemId] = lastOut;
      }
    }
    final slowItems =
        items.where((item) {
          if (item.currentStock <= 0) return false;
          final lastOut = lastOutByItem[item.id];
          return lastOut == null || lastOut.isBefore(cutoff);
        }).toList()..sort((left, right) {
          final leftDate = lastOutByItem[left.id];
          final rightDate = lastOutByItem[right.id];
          if (leftDate == null && rightDate != null) return -1;
          if (leftDate != null && rightDate == null) return 1;
          if (leftDate == null || rightDate == null) {
            return left.name.toLowerCase().compareTo(right.name.toLowerCase());
          }
          return leftDate.compareTo(rightDate);
        });
    return [
      for (final item in slowItems)
        [
          item.sku,
          item.name,
          item.category,
          item.currentStock,
          item.unitOfMeasure.label,
          lastOutByItem[item.id] == null
              ? 'Never issued'
              : _date(lastOutByItem[item.id]!),
          lastOutByItem[item.id] == null
              ? null
              : generatedAt.difference(lastOutByItem[item.id]!).inDays,
          item.stockValue,
        ],
    ];
  }

  List<List<Object?>> _lowStock(List<StorageItem> items) {
    final lowItems = items.where((item) => item.isLowStock).toList()
      ..sort((left, right) {
        final byStock = left.currentStock.compareTo(right.currentStock);
        return byStock != 0
            ? byStock
            : left.name.toLowerCase().compareTo(right.name.toLowerCase());
      });
    return [
      for (final item in lowItems)
        [
          item.sku,
          item.name,
          item.category,
          item.currentStock,
          item.minStock,
          item.minStock! - item.currentStock,
          item.unitOfMeasure.label,
          item.location,
        ],
    ];
  }

  List<List<Object?>> _expiring(
    List<StorageItem> items,
    List<StockBatchBalance> batches,
    List<StorageLocation> locations, {
    required DateTime generatedAt,
    required int windowDays,
  }) {
    if (windowDays < 0) throw ArgumentError.value(windowDays, 'windowDays');
    final itemById = {for (final item in items) item.id: item};
    final locationById = {
      for (final location in locations) location.id: location,
    };
    final today = _startOfDay(generatedAt);
    final cutoff = today.add(Duration(days: windowDays));
    final expiringBatches =
        batches.where((batch) {
          final expiryDate = batch.expiryDate;
          return batch.quantity > 0 &&
              expiryDate != null &&
              !_startOfDay(expiryDate).isAfter(cutoff);
        }).toList()..sort((left, right) {
          final byExpiry = left.expiryDate!.compareTo(right.expiryDate!);
          if (byExpiry != 0) return byExpiry;
          return left.itemId.compareTo(right.itemId);
        });
    return [
      for (final batch in expiringBatches)
        [
          itemById[batch.itemId]?.sku ?? '',
          itemById[batch.itemId]?.name ?? batch.itemId,
          batch.batchNumber ?? 'Untracked stock',
          _date(batch.expiryDate!),
          _startOfDay(batch.expiryDate!).difference(today).inDays,
          batch.quantity,
          itemById[batch.itemId]?.unitOfMeasure.label ?? '',
          _locationName(batch.locationId, locationById),
        ],
    ];
  }

  static String _locationName(
    String? id,
    Map<String, StorageLocation> locationById,
  ) {
    if (id == null) return '';
    final location = locationById[id];
    return location == null ? id : locationPath(location, locationById.values);
  }

  static DateTime _startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static String _dateTime(DateTime value) {
    final local = value.toLocal();
    return '${_date(local)} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}

class _CategoryTotal {
  int itemCount = 0;
  int units = 0;
  double value = 0;
}
