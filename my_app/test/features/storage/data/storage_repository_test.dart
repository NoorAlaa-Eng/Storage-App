import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:my_app/features/storage/data/storage_repository.dart';
import 'package:my_app/features/storage/models/stock_movement.dart';
import 'package:my_app/features/storage/models/storage_item.dart';
import 'package:my_app/features/storage/models/storage_location.dart';

void main() {
  test(
    'repository derives stock from movement records and archives items',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'storehouse-repository-test-',
      );
      try {
        Hive.init(directory.path);
        final itemsBox = await Hive.openBox<String>('test_items');
        final movementsBox = await Hive.openBox<String>('test_movements');
        final locationsBox = await Hive.openBox<String>('test_locations');
        final repository = HiveStorageRepository(
          itemsBox,
          movementsBox,
          locationsBox,
        );
        final locationIds = await _createLocationTree(repository);
        final firstItem = _item(
          id: 'first',
          name: 'Tent',
          createdAt: DateTime.utc(2025),
        ).copyWith(defaultLocationId: locationIds.binId);
        final secondItem = _item(
          id: 'second',
          name: 'Chair',
          createdAt: DateTime.utc(2026),
        ).copyWith(defaultLocationId: locationIds.binId);

        await repository.addItem(
          firstItem,
          openingStock: 2,
          locationId: locationIds.binId,
        );
        await repository.addItem(
          secondItem,
          openingStock: 1,
          locationId: locationIds.binId,
        );
        expect((await repository.getItems()).map((item) => item.currentStock), [
          1,
          2,
        ]);

        await repository.updateItem(firstItem.copyWith(costPrice: 3.5));
        final increasedItem = await repository.changeStock(
          firstItem.id,
          locationIds.binId,
          2,
        );
        expect(increasedItem.currentStock, 4);
        await expectLater(
          repository.changeStock(firstItem.id, locationIds.binId, -5),
          throwsA(isA<InsufficientStockException>()),
        );
        expect(
          (await repository.getItems())
              .singleWhere((item) => item.id == firstItem.id)
              .stockValue,
          14,
        );

        await repository.updateItem(secondItem.copyWith(isActive: false));
        expect((await repository.getItems()).map((item) => item.id), [
          firstItem.id,
        ]);
        final movements = await repository.getMovements(itemId: firstItem.id);
        expect(movements, hasLength(2));
        expect(
          movements.map((movement) => movement.type),
          containsAll([
            StockMovementType.openingBalance,
            StockMovementType.inStock,
          ]),
        );
        expect(
          movements.every(
            (movement) => movement.locationId == locationIds.binId,
          ),
          isTrue,
        );
        await expectLater(
          repository.updateItem(
            StorageItem(
              id: 'missing',
              sku: 'SKU-MISSING',
              name: 'Missing item',
              category: 'General',
              location: 'Shelf',
              defaultLocationId: locationIds.binId,
            ),
          ),
          throwsA(isA<StateError>()),
        );
      } finally {
        await Hive.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test('migration turns legacy quantity into one opening movement', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-migration-test-',
    );
    try {
      Hive.init(directory.path);
      final itemsBox = await Hive.openBox<String>('legacy_items');
      final movementsBox = await Hive.openBox<String>('legacy_movements');
      final locationsBox = await Hive.openBox<String>('legacy_locations');
      final createdAt = DateTime.utc(2024, 4, 5);
      await itemsBox.put(
        'legacy-id',
        jsonEncode({
          'id': 'legacy-id',
          'name': 'Old toolbox',
          'category': 'Tools',
          'quantity': 7,
          'location': 'Garage',
          'notes': 'Original note',
          'lowStockThreshold': 2,
          'createdAt': createdAt.toIso8601String(),
          'updatedAt': createdAt.toIso8601String(),
        }),
      );
      final repository = HiveStorageRepository(
        itemsBox,
        movementsBox,
        locationsBox,
      );

      final migratedItems = await repository.getItems();
      expect(migratedItems, hasLength(1));
      expect(migratedItems.single.currentStock, 7);
      expect(migratedItems.single.minStock, 2);
      expect(migratedItems.single.sku, startsWith('SKU-'));

      final openingMovements = await repository.getMovements(
        itemId: 'legacy-id',
      );
      expect(openingMovements, hasLength(1));
      expect(openingMovements.single.type, StockMovementType.openingBalance);
      expect(openingMovements.single.quantity, 7);
      expect(openingMovements.single.reason, 'Opening balance');
      expect(
        openingMovements.single.locationId,
        migratedItems.single.defaultLocationId,
      );
      final locationPathText = migratedItems.single.location;
      expect(locationPathText, contains('Garage'));

      await repository.getItems();
      expect(await repository.getMovements(itemId: 'legacy-id'), hasLength(1));
      final migratedJson =
          jsonDecode(itemsBox.get('legacy-id')!) as Map<String, Object?>;
      expect(migratedJson.containsKey('quantity'), isFalse);
      expect(migratedJson.containsKey('location'), isFalse);
      expect(migratedJson['schemaVersion'], 3);
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });

  test('SKU is unique without regard to letter case', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-sku-test-',
    );
    try {
      Hive.init(directory.path);
      final repository = HiveStorageRepository(
        await Hive.openBox<String>('sku_items'),
        await Hive.openBox<String>('sku_movements'),
        await Hive.openBox<String>('sku_locations'),
      );
      final locationIds = await _createLocationTree(repository);
      await repository.addItem(
        _item(
          id: 'one',
          name: 'First',
          createdAt: DateTime.utc(2025),
        ).copyWith(barcode: 'BAR-1'),
        openingStock: 0,
        locationId: locationIds.binId,
      );

      await expectLater(
        repository.addItem(
          StorageItem(
            id: 'two',
            sku: 'sku-one',
            name: 'Duplicate',
            category: 'General',
            location: 'Shelf',
            defaultLocationId: locationIds.binId,
          ),
          openingStock: 0,
          locationId: locationIds.binId,
        ),
        throwsA(isA<DuplicateSkuException>()),
      );
      await expectLater(
        repository.addItem(
          StorageItem(
            id: 'three',
            sku: 'OTHER-3',
            barcode: 'bar-1',
            name: 'Duplicate barcode',
            category: 'General',
          ),
          openingStock: 0,
          locationId: locationIds.binId,
        ),
        throwsA(isA<DuplicateBarcodeException>()),
      );
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });

  test(
    'stock movements transfer stock and filter by movement details',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'storehouse-movements-test-',
      );
      try {
        Hive.init(directory.path);
        final repository = HiveStorageRepository(
          await Hive.openBox<String>('movement_items'),
          await Hive.openBox<String>('movement_records'),
          await Hive.openBox<String>('movement_locations'),
        );
        final ids = await _createLocationTree(repository);
        final secondBin = StorageLocation(
          name: 'Bin 2',
          level: LocationLevel.bin,
          parentId: ids.shelfId,
        );
        await repository.addLocation(secondBin);
        final item = _item(
          id: 'movement-item',
          name: 'Stock item',
          createdAt: DateTime.utc(2025),
        );
        await repository.addItem(item, openingStock: 0, locationId: ids.binId);
        await repository.recordMovement(
          StockMovement(
            id: 'receipt-1',
            itemId: item.id,
            toLocationId: ids.binId,
            type: StockMovementType.inStock,
            quantity: 10,
            unit: item.unitOfMeasure,
            reason: 'Supplier receipt',
            batchNumber: 'LOT-7',
            expiryDate: DateTime.utc(2027, 7, 1),
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        );

        await repository.recordMovement(
          StockMovement(
            id: 'issue-1',
            itemId: item.id,
            fromLocationId: ids.binId,
            type: StockMovementType.outStock,
            quantity: 3,
            unit: item.unitOfMeasure,
            reason: 'Customer order',
            referenceNumber: 'SO-17',
            supplierCustomer: 'Customer A',
            batchNumber: 'LOT-7',
            expiryDate: DateTime.utc(2027, 7, 1),
            note: 'Urgent shipment',
            createdBy: 'nour',
            createdAt: DateTime.utc(2026, 1, 2),
          ),
        );

        await repository.recordMovement(
          StockMovement(
            id: 'transfer-1',
            itemId: item.id,
            fromLocationId: ids.binId,
            toLocationId: secondBin.id,
            type: StockMovementType.transfer,
            quantity: 5,
            unit: item.unitOfMeasure,
            reason: 'Reorganizing shelves',
            batchNumber: 'LOT-7',
            expiryDate: DateTime.utc(2027, 7, 1),
            batchReceivedAt: DateTime.utc(2026, 1, 1),
            createdAt: DateTime.utc(2026, 1, 3),
          ),
        );
        await repository.recordMovement(
          StockMovement(
            id: 'damaged-1',
            itemId: item.id,
            fromLocationId: secondBin.id,
            type: StockMovementType.adjustment,
            quantity: 1,
            unit: item.unitOfMeasure,
            reason: 'damaged',
            batchNumber: 'LOT-7',
            expiryDate: DateTime.utc(2027, 7, 1),
            batchReceivedAt: DateTime.utc(2026, 1, 1),
            createdAt: DateTime.utc(2026, 1, 4),
          ),
        );
        await repository.recordMovement(
          StockMovement(
            id: 'found-1',
            itemId: item.id,
            toLocationId: ids.binId,
            type: StockMovementType.adjustment,
            quantity: 2,
            unit: item.unitOfMeasure,
            reason: 'found',
            createdAt: DateTime.utc(2026, 1, 5),
          ),
        );
        await expectLater(
          repository.recordMovement(
            StockMovement(
              itemId: item.id,
              fromLocationId: secondBin.id,
              type: StockMovementType.outStock,
              quantity: 10,
              unit: item.unitOfMeasure,
              reason: 'Too many',
            ),
          ),
          throwsA(isA<InsufficientStockException>()),
        );

        final storedItem = (await repository.getItems()).single;
        expect(storedItem.currentStock, 8);
        expect(storedItem.stockByLocation[ids.binId], 4);
        expect(storedItem.stockByLocation[secondBin.id], 4);
        expect(
          await repository.getMovements(type: StockMovementType.transfer),
          hasLength(1),
        );
        expect(
          await repository.getMovements(locationId: secondBin.id),
          hasLength(2),
        );
        final savedIssue = (await repository.getMovements(
          type: StockMovementType.outStock,
          fromDate: DateTime.utc(2026, 1, 2),
          toDate: DateTime.utc(2026, 1, 2, 23, 59, 59),
        )).single;
        expect(savedIssue.referenceNumber, 'SO-17');
        expect(savedIssue.supplierCustomer, 'Customer A');
        expect(savedIssue.batchNumber, 'LOT-7');
        expect(savedIssue.expiryDate, DateTime.utc(2027, 7, 1));
        expect(savedIssue.note, 'Urgent shipment');
        expect(savedIssue.createdBy, 'nour');
      } finally {
        await Hive.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'batch balances suggest FEFO and reject issue beyond selected lot',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'storehouse-batch-test-',
      );
      try {
        Hive.init(directory.path);
        final repository = HiveStorageRepository(
          await Hive.openBox<String>('batch_items'),
          await Hive.openBox<String>('batch_movements'),
          await Hive.openBox<String>('batch_locations'),
        );
        final ids = await _createLocationTree(repository);
        final item = _item(
          id: 'batch-item',
          name: 'Milk',
          createdAt: DateTime.utc(2026),
        );
        await repository.addItem(item, openingStock: 0, locationId: ids.binId);
        final laterExpiry = DateTime.utc(2027, 2, 1);
        final soonerExpiry = DateTime.utc(2027, 1, 1);
        await repository.recordMovement(
          StockMovement(
            id: 'lot-later',
            itemId: item.id,
            toLocationId: ids.binId,
            type: StockMovementType.inStock,
            quantity: 4,
            unit: item.unitOfMeasure,
            reason: 'Supplier receipt',
            batchNumber: 'LOT-LATER',
            expiryDate: laterExpiry,
            createdAt: DateTime.utc(2026, 12, 1),
          ),
        );
        await repository.recordMovement(
          StockMovement(
            id: 'lot-sooner',
            itemId: item.id,
            toLocationId: ids.binId,
            type: StockMovementType.inStock,
            quantity: 2,
            unit: item.unitOfMeasure,
            reason: 'Supplier receipt',
            batchNumber: 'LOT-SOONER',
            expiryDate: soonerExpiry,
            createdAt: DateTime.utc(2026, 12, 2),
          ),
        );

        final suggestions = await repository.getBatchBalances(
          itemId: item.id,
          locationId: ids.binId,
        );
        expect(suggestions.map((batch) => batch.batchNumber), [
          'LOT-SOONER',
          'LOT-LATER',
        ]);
        expect(suggestions.map((batch) => batch.quantity), [2, 4]);

        await expectLater(
          repository.recordMovement(
            StockMovement(
              itemId: item.id,
              fromLocationId: ids.binId,
              type: StockMovementType.outStock,
              quantity: 3,
              unit: item.unitOfMeasure,
              reason: 'Customer order',
              batchNumber: 'LOT-SOONER',
              expiryDate: soonerExpiry,
            ),
          ),
          throwsA(isA<InsufficientStockException>()),
        );
        await repository.recordMovement(
          StockMovement(
            itemId: item.id,
            fromLocationId: ids.binId,
            type: StockMovementType.outStock,
            quantity: 2,
            unit: item.unitOfMeasure,
            reason: 'Customer order',
            batchNumber: 'LOT-SOONER',
            expiryDate: soonerExpiry,
          ),
        );
        expect(
          (await repository.getBatchBalances(
            itemId: item.id,
          )).map((batch) => batch.batchNumber),
          ['LOT-LATER'],
        );
      } finally {
        await Hive.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'location tree stock is calculated by bin and protects archived stock',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'storehouse-location-test-',
      );
      try {
        Hive.init(directory.path);
        final repository = HiveStorageRepository(
          await Hive.openBox<String>('location_items'),
          await Hive.openBox<String>('location_movements'),
          await Hive.openBox<String>('location_locations'),
        );
        final ids = await _createLocationTree(repository);
        final secondBin = StorageLocation(
          name: 'Bin 2',
          level: LocationLevel.bin,
          parentId: ids.shelfId,
        );
        await repository.addLocation(secondBin);

        final item = _item(
          id: 'multi-location',
          name: 'Stocked item',
          createdAt: DateTime.utc(2025),
        );
        await repository.addItem(item, openingStock: 3, locationId: ids.binId);
        await repository.changeStock(item.id, secondBin.id, 2);
        final stockedItem = (await repository.getItems()).single;
        expect(stockedItem.currentStock, 5);
        expect(stockedItem.stockByLocation[ids.binId], 3);
        expect(stockedItem.stockByLocation[secondBin.id], 2);
        expect(stockedItem.location, contains('Bin 2'));
        await repository.updateLocation(secondBin.copyWith(name: 'Bulk bin'));
        expect(
          (await repository.getItems()).single.location,
          contains('Bulk bin'),
        );
        await expectLater(
          repository.addLocation(
            StorageLocation(
              name: 'Bin 1',
              level: LocationLevel.bin,
              parentId: ids.shelfId,
            ),
          ),
          throwsA(isA<DuplicateLocationNameException>()),
        );
        await expectLater(
          repository.changeStock(item.id, secondBin.id, -3),
          throwsA(isA<InsufficientStockException>()),
        );

        await expectLater(
          repository.archiveLocation(ids.binId),
          throwsA(isA<LocationHasStockException>()),
        );
        await repository.changeStock(item.id, secondBin.id, -2);
        await repository.archiveLocation(secondBin.id);
        await expectLater(
          repository.archiveLocation(ids.shelfId),
          throwsA(isA<LocationHasActiveChildrenException>()),
        );
        final archivedLocations = await repository.getLocations(
          includeArchived: true,
        );
        expect(
          archivedLocations
              .singleWhere((location) => location.id == secondBin.id)
              .isActive,
          isFalse,
        );
        await repository.restoreLocation(secondBin.id);
        expect(
          (await repository.getLocations()).any(
            (location) => location.id == secondBin.id,
          ),
          isTrue,
        );
      } finally {
        await Hive.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test('phase 1 movement records migrate onto the item default bin', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-location-migration-test-',
    );
    try {
      Hive.init(directory.path);
      final itemsBox = await Hive.openBox<String>('location_migration_items');
      final movementsBox = await Hive.openBox<String>(
        'location_migration_movements',
      );
      final locationsBox = await Hive.openBox<String>(
        'location_migration_locations',
      );
      final createdAt = DateTime.utc(2025, 2, 1);
      await itemsBox.put(
        'phase-one-item',
        jsonEncode({
          'schemaVersion': 2,
          'id': 'phase-one-item',
          'sku': 'TOOL-1',
          'name': 'Tool box',
          'category': 'Tools',
          'location': 'Garage shelf',
          'notes': '',
          'unitOfMeasure': 'piece',
          'baseUnit': 'piece',
          'conversionFactor': 1,
          'costPrice': 0,
          'sellingPrice': 0,
          'minStock': null,
          'photoBase64': null,
          'isActive': true,
          'createdAt': createdAt.toIso8601String(),
          'updatedAt': createdAt.toIso8601String(),
        }),
      );
      await movementsBox.put(
        'phase-one-opening',
        jsonEncode({
          'id': 'phase-one-opening',
          'itemId': 'phase-one-item',
          'type': 'openingBalance',
          'quantity': 5,
          'unit': 'piece',
          'reason': 'Opening balance',
          'createdAt': createdAt.toIso8601String(),
        }),
      );
      await movementsBox.put(
        'phase-one-in',
        jsonEncode({
          'id': 'phase-one-in',
          'itemId': 'phase-one-item',
          'type': 'inStock',
          'quantity': 3,
          'unit': 'piece',
          'reason': 'Quick stock update',
          'createdAt': createdAt.toIso8601String(),
        }),
      );
      final repository = HiveStorageRepository(
        itemsBox,
        movementsBox,
        locationsBox,
      );

      final migratedItem = (await repository.getItems()).single;
      final migratedMovements = await repository.getMovements(
        itemId: 'phase-one-item',
      );
      expect(migratedItem.currentStock, 8);
      expect(migratedItem.location, contains('Garage shelf'));
      expect(migratedMovements.map((movement) => movement.locationId).toSet(), {
        migratedItem.defaultLocationId,
      });

      await repository.getItems();
      expect(
        (await repository.getMovements(itemId: 'phase-one-item')).length,
        2,
      );
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });

  test('stock count persists and posts count-correction movements', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-stock-count-test-',
    );
    try {
      Hive.init(directory.path);
      final itemsBox = await Hive.openBox<String>('count_items');
      final movementsBox = await Hive.openBox<String>('count_movements');
      final locationsBox = await Hive.openBox<String>('count_locations');
      final countsBox = await Hive.openBox<String>('count_sessions');
      final repository = HiveStorageRepository(
        itemsBox,
        movementsBox,
        locationsBox,
        countsBox,
      );
      final locationIds = await _createLocationTree(repository);
      final stockedItem = _item(
        id: 'count-stocked',
        name: 'Stocked item',
        createdAt: DateTime.utc(2026),
      );
      final foundItem = _item(
        id: 'count-found',
        name: 'Found item',
        createdAt: DateTime.utc(2026),
      );
      await repository.addItem(
        stockedItem,
        openingStock: 0,
        locationId: locationIds.binId,
      );
      await repository.recordMovement(
        StockMovement(
          itemId: stockedItem.id,
          toLocationId: locationIds.binId,
          type: StockMovementType.inStock,
          quantity: 5,
          unit: stockedItem.unitOfMeasure,
          reason: 'Supplier receipt',
          batchNumber: 'COUNT-LOT',
          batchReceivedAt: DateTime.utc(2026, 1, 1),
          expiryDate: DateTime.utc(2027, 1, 1),
        ),
      );
      await repository.addItem(
        foundItem,
        openingStock: 0,
        locationId: locationIds.binId,
      );

      final started = await repository.beginStockCount(
        locationId: 'test-shelf',
        createdBy: 'Warehouse admin',
      );
      expect(started.lines, hasLength(1));
      expect(started.lines.single.systemQuantity, 5);
      final withFoundItem = await repository.addStockCountLine(
        started.id,
        foundItem.id,
        locationIds.binId,
      );
      final counted = withFoundItem.copyWith(
        lines: [
          for (final line in withFoundItem.lines)
            line.copyWith(
              countedQuantity: line.itemId == stockedItem.id ? 3 : 2,
            ),
        ],
      );
      await repository.saveStockCountSession(counted);

      final reloaded = (await repository.getStockCountSessions()).single;
      expect(reloaded.lines.map((line) => line.countedQuantity), [3, 2]);
      final completed = await repository.completeStockCount(
        started.id,
        createdBy: 'Warehouse admin',
      );
      expect(completed.isCompleted, isTrue);
      expect(
        (await repository.getItems())
            .singleWhere((item) => item.id == stockedItem.id)
            .currentStock,
        3,
      );
      expect(
        (await repository.getItems())
            .singleWhere((item) => item.id == foundItem.id)
            .currentStock,
        2,
      );
      final remainingLot = (await repository.getBatchBalances(
        itemId: stockedItem.id,
      )).single;
      expect(remainingLot.batchNumber, 'COUNT-LOT');
      expect(remainingLot.quantity, 3);
      expect(
        (await repository.getMovements())
            .where((movement) => movement.type == StockMovementType.adjustment)
            .map((movement) => movement.reason),
        everyElement('count correction'),
      );

      final unlistedItem = _item(
        id: 'count-unlisted',
        name: 'Unlisted item',
        createdAt: DateTime.utc(2026),
      );
      await repository.addItem(
        unlistedItem,
        openingStock: 0,
        locationId: locationIds.binId,
      );
      final changedWhileCounting = await repository.beginStockCount(
        locationId: 'test-shelf',
        createdBy: 'Warehouse admin',
      );
      expect(
        changedWhileCounting.lines.any(
          (line) => line.itemId == unlistedItem.id,
        ),
        isFalse,
      );
      await repository.changeStock(unlistedItem.id, locationIds.binId, 1);
      await repository.saveStockCountSession(
        changedWhileCounting.copyWith(
          lines: [
            for (final line in changedWhileCounting.lines)
              line.copyWith(countedQuantity: line.systemQuantity),
          ],
        ),
      );
      await expectLater(
        repository.completeStockCount(
          changedWhileCounting.id,
          createdBy: 'Warehouse admin',
        ),
        throwsA(isA<StateError>()),
      );
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
}

StorageItem _item({
  required String id,
  required String name,
  required DateTime createdAt,
}) {
  return StorageItem(
    id: id,
    name: name,
    category: 'General',
    location: 'Shelf',
    createdAt: createdAt,
  );
}

Future<_LocationIds> _createLocationTree(StorageRepository repository) async {
  final warehouse = StorageLocation(
    id: 'test-warehouse',
    name: 'Main warehouse',
    level: LocationLevel.warehouse,
  );
  final zone = StorageLocation(
    id: 'test-zone',
    name: 'Zone A',
    level: LocationLevel.zone,
    parentId: warehouse.id,
  );
  final aisle = StorageLocation(
    id: 'test-aisle',
    name: 'Aisle 1',
    level: LocationLevel.aisle,
    parentId: zone.id,
  );
  final shelf = StorageLocation(
    id: 'test-shelf',
    name: 'Shelf 1',
    level: LocationLevel.shelf,
    parentId: aisle.id,
  );
  final bin = StorageLocation(
    id: 'test-bin',
    name: 'Bin 1',
    level: LocationLevel.bin,
    parentId: shelf.id,
  );
  for (final location in [warehouse, zone, aisle, shelf, bin]) {
    await repository.addLocation(location);
  }
  return _LocationIds(shelfId: shelf.id, binId: bin.id);
}

class _LocationIds {
  const _LocationIds({required this.shelfId, required this.binId});

  final String shelfId;
  final String binId;
}
