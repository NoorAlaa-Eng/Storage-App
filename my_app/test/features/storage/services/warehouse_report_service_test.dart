import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/storage/models/stock_batch_balance.dart';
import 'package:my_app/features/storage/models/stock_movement.dart';
import 'package:my_app/features/storage/models/storage_item.dart';
import 'package:my_app/features/storage/models/storage_location.dart';
import 'package:my_app/features/storage/services/report_export_service.dart';
import 'package:my_app/features/storage/services/warehouse_report_service.dart';

void main() {
  final service = WarehouseReportService();
  final warehouse = StorageLocation(
    id: 'warehouse',
    name: 'Main',
    level: LocationLevel.warehouse,
  );
  final bin = StorageLocation(
    id: 'bin',
    name: 'B-1',
    level: LocationLevel.bin,
    parentId: 'warehouse',
  );
  final olderOut = _movement(
    id: 'old-out',
    itemId: 'slow',
    type: StockMovementType.outStock,
    createdAt: DateTime.utc(2026, 6, 1),
    fromLocationId: 'bin',
  );
  final recentOut = _movement(
    id: 'recent-out',
    itemId: 'active',
    type: StockMovementType.outStock,
    createdAt: DateTime.utc(2026, 12, 1),
    fromLocationId: 'bin',
  );

  test(
    'stock and low-stock reports calculate item, location, and value rows',
    () {
      final item =
          _item(
            id: 'item-1',
            name: 'Tape',
            sku: 'TAPE-1',
            stock: 3,
            minStock: 4,
            cost: 2.5,
          ).withLocationStock(
            stock: const {'bin': 3},
            paths: const {'bin': 'Main / B-1'},
          );
      final secondItem = _item(
        id: 'item-2',
        name: 'Gloves',
        sku: 'GLOVE-1',
        stock: 5,
        minStock: 2,
        cost: 4,
      );

      final stockByItem = service.buildReport(
        type: WarehouseReportType.stockByItem,
        items: [item, secondItem],
        movements: const [],
        locations: [warehouse, bin],
        batchBalances: const [],
      );
      final stockByLocation = service.buildReport(
        type: WarehouseReportType.stockByLocation,
        items: [item, secondItem],
        movements: const [],
        locations: [warehouse, bin],
        batchBalances: const [],
      );
      final stockValue = service.buildReport(
        type: WarehouseReportType.stockValue,
        items: [item, secondItem],
        movements: const [],
        locations: [warehouse, bin],
        batchBalances: const [],
      );
      final lowStock = service.buildReport(
        type: WarehouseReportType.lowStock,
        items: [item, secondItem],
        movements: const [],
        locations: [warehouse, bin],
        batchBalances: const [],
      );

      final tapeRow = stockByItem.rows.singleWhere((row) => row[0] == 'TAPE-1');
      expect(tapeRow[3], 3);
      expect(tapeRow[6], 7.5);
      expect(stockByLocation.rows.single[2], 'Main / B-1');
      expect(stockByLocation.rows.single[5], 7.5);
      expect(stockValue.rows.single[2], 8);
      expect(stockValue.rows.single[3], 27.5);
      expect(lowStock.rows, hasLength(1));
      expect(lowStock.rows.single[5], 1);
    },
  );

  test(
    'movement report applies inclusive dates and slow stock uses OUT only',
    () {
      final items = [
        _item(id: 'slow', name: 'Slow', sku: 'SLOW', stock: 2),
        _item(id: 'active', name: 'Active', sku: 'ACTIVE', stock: 2),
        _item(id: 'never', name: 'Never issued', sku: 'NEVER', stock: 1),
      ];
      final inbound = _movement(
        id: 'in-range',
        itemId: 'active',
        type: StockMovementType.inStock,
        createdAt: DateTime.utc(2026, 12, 2, 12),
        toLocationId: 'bin',
      );
      final outsideRange = _movement(
        id: 'out-range',
        itemId: 'active',
        type: StockMovementType.inStock,
        createdAt: DateTime.utc(2026, 11, 30, 12),
        toLocationId: 'bin',
      );

      final movementReport = service.buildReport(
        type: WarehouseReportType.movements,
        items: items,
        movements: [inbound, outsideRange],
        locations: [warehouse, bin],
        batchBalances: const [],
        startDate: DateTime(2026, 12, 2),
        endDate: DateTime(2026, 12, 2),
      );
      final slowReport = service.buildReport(
        type: WarehouseReportType.slowMoving,
        items: items,
        movements: [olderOut, recentOut],
        locations: [warehouse, bin],
        batchBalances: const [],
        slowMovingDays: 90,
        now: DateTime(2026, 12, 14),
      );

      expect(movementReport.rows, hasLength(1));
      expect(movementReport.rows.single[3], 'Active');
      expect(slowReport.rows.map((row) => row[1]), ['Never issued', 'Slow']);
    },
  );

  test(
    'expiry report includes expired and upcoming batches within its window',
    () {
      final item = _item(id: 'food', name: 'Food', sku: 'FOOD', stock: 8);
      final report = service.buildReport(
        type: WarehouseReportType.expiring,
        items: [item],
        movements: const [],
        locations: [warehouse, bin],
        batchBalances: [
          _batch(expiryDate: DateTime(2026, 12, 13), quantity: 2),
          _batch(expiryDate: DateTime(2027, 1, 10), quantity: 3),
          _batch(expiryDate: DateTime(2027, 2, 1), quantity: 3),
        ],
        expiryWindowDays: 30,
        now: DateTime(2026, 12, 14),
      );

      expect(report.rows, hasLength(2));
      expect(report.rows.map((row) => row[4]), [-1, 27]);
    },
  );

  test(
    'exports produce a readable Excel workbook and a PDF document',
    () async {
      final report = service.buildReport(
        type: WarehouseReportType.stockByItem,
        items: [_item(id: 'item', name: 'Tape', sku: 'TAPE', stock: 5)],
        movements: const [],
        locations: const [],
        batchBalances: const [],
        now: DateTime(2026, 12, 14),
      );
      final exporter = ReportExportService();

      final excelBytes = exporter.createExcel(report);
      final workbook = Excel.decodeBytes(excelBytes);
      final pdfBytes = await exporter.createPdf(report);

      expect(workbook.tables['Sheet1']!.rows.length, 2);
      expect(
        workbook.tables['Sheet1']!.rows[1][1]!.value,
        isA<TextCellValue>(),
      );
      expect(String.fromCharCodes(pdfBytes.take(4)), '%PDF');
    },
  );
}

StorageItem _item({
  required String id,
  required String name,
  required String sku,
  required int stock,
  int? minStock,
  double cost = 0,
}) {
  return StorageItem(
    id: id,
    sku: sku,
    name: name,
    category: 'General',
    costPrice: cost,
    minStock: minStock,
  ).withCurrentStock(stock);
}

StockMovement _movement({
  required String id,
  required String itemId,
  required StockMovementType type,
  required DateTime createdAt,
  String? fromLocationId,
  String? toLocationId,
}) {
  return StockMovement(
    id: id,
    itemId: itemId,
    type: type,
    quantity: 1,
    unit: UnitOfMeasure.piece,
    reason: 'test',
    fromLocationId: fromLocationId,
    toLocationId: toLocationId,
    createdAt: createdAt,
  );
}

StockBatchBalance _batch({
  required DateTime expiryDate,
  required int quantity,
}) {
  return StockBatchBalance(
    itemId: 'food',
    locationId: 'bin',
    batchNumber: 'LOT-$quantity',
    expiryDate: expiryDate,
    receivedAt: DateTime(2026, 11),
    quantity: quantity,
  );
}
