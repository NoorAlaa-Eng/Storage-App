import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/storage/data/activity_log_repository.dart';
import 'package:my_app/features/storage/data/storage_repository.dart';
import 'package:my_app/features/storage/models/stock_movement.dart';
import 'package:my_app/features/storage/models/stock_count_session.dart';
import 'package:my_app/features/storage/models/stock_batch_balance.dart';
import 'package:my_app/features/storage/models/storage_item.dart';
import 'package:my_app/features/storage/models/storage_location.dart';
import 'package:my_app/features/storage/state/storage_controller.dart';

void main() {
  test(
    'controller persists stock changes, metadata edits, and archive undo',
    () async {
      final repository = _MemoryStorageRepository();
      final activityLog = InMemoryActivityLogRepository();
      final firstItem = _item('First item');
      final secondItem = _item('Second item');
      await repository.addItem(
        firstItem,
        openingStock: 2,
        locationId: repository.binId,
      );
      await repository.addItem(
        secondItem,
        openingStock: 1,
        locationId: repository.binId,
      );

      final container = ProviderContainer(
        overrides: [
          storageRepositoryProvider.overrideWithValue(repository),
          activityLogRepositoryProvider.overrideWithValue(activityLog),
          currentActorProvider.overrideWithValue('Nour'),
        ],
      );
      addTearDown(container.dispose);
      await container.read(storageControllerProvider.future);
      final controller = container.read(storageControllerProvider.notifier);

      final addedItem = _item('New item');
      await controller.addItem(
        addedItem,
        openingStock: 4,
        locationId: repository.binId,
      );
      final storedAddedItem = container
          .read(storageControllerProvider)
          .requireValue
          .items
          .first;
      expect(storedAddedItem.id, addedItem.id);
      expect(storedAddedItem.currentStock, 4);
      expect(storedAddedItem.defaultLocationId, repository.binId);
      expect(
        (await repository.getMovements(itemId: addedItem.id)).single.type,
        StockMovementType.openingBalance,
      );

      await controller.adjustStock(firstItem.id, repository.binId, 3);
      expect(
        container
            .read(storageControllerProvider)
            .requireValue
            .items
            .singleWhere((item) => item.id == firstItem.id)
            .currentStock,
        5,
      );
      expect(
        container
            .read(storageControllerProvider)
            .requireValue
            .movements
            .where((movement) => movement.itemId == firstItem.id),
        hasLength(2),
      );
      await controller.adjustStock(firstItem.id, repository.binId, -1);
      expect(
        (await repository.getMovements(
          itemId: firstItem.id,
        )).map((movement) => movement.type),
        containsAll([StockMovementType.inStock, StockMovementType.outStock]),
      );

      await controller.updateItem(firstItem.copyWith(sellingPrice: 12));
      final updatedItem = container
          .read(storageControllerProvider)
          .requireValue
          .items
          .singleWhere((item) => item.id == firstItem.id);
      expect(updatedItem.sellingPrice, 12);
      expect(updatedItem.currentStock, 4);

      final archivedItem = await controller.archiveItem(secondItem.id);
      expect(archivedItem.id, secondItem.id);
      expect(
        container
            .read(storageControllerProvider)
            .requireValue
            .items
            .any((item) => item.id == secondItem.id),
        isFalse,
      );
      await controller.restoreItem(archivedItem);
      expect(
        container
            .read(storageControllerProvider)
            .requireValue
            .items
            .singleWhere((item) => item.id == secondItem.id)
            .currentStock,
        1,
      );
      final loggedActivities = await activityLog.getEntries();
      expect(loggedActivities, isNotEmpty);
      expect(
        loggedActivities
            .where((entry) => entry.entityType == 'Item')
            .every((entry) => entry.actor == 'Nour'),
        isTrue,
      );
      expect(
        loggedActivities.map((entry) => entry.action),
        containsAll([
          'Added item',
          'Edited item',
          'Archived item',
          'Restored item',
        ]),
      );
    },
  );

  test('archive persistence failure leaves the item active', () async {
    final item = _item('Keep me');
    final repository = _MemoryStorageRepository()
      ..items.add(item.withCurrentStock(2))
      ..failNextUpdate = true;

    final container = ProviderContainer(
      overrides: [storageRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(storageControllerProvider.future);
    final controller = container.read(storageControllerProvider.notifier);

    await expectLater(
      controller.archiveItem(item.id),
      throwsA(isA<StoragePersistenceException>()),
    );
    expect(
      container.read(storageControllerProvider).requireValue.items.single.id,
      item.id,
    );
  });

  test(
    'controller refreshes inventory after confirming a stock count',
    () async {
      final repository = _MemoryStorageRepository();
      final item = _item('Counted item');
      await repository.addItem(
        item,
        openingStock: 5,
        locationId: repository.binId,
      );
      final container = ProviderContainer(
        overrides: [storageRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(storageControllerProvider.future);
      final controller = container.read(storageControllerProvider.notifier);

      final session = await controller.beginStockCount(
        locationId: 'warehouse',
        createdBy: 'Manager',
      );
      final counted = session.copyWith(
        lines: [
          for (final line in session.lines) line.copyWith(countedQuantity: 3),
        ],
      );
      await controller.saveStockCountSession(counted);
      final completed = await controller.completeStockCount(
        session.id,
        createdBy: 'Manager',
      );

      final state = container.read(storageControllerProvider).requireValue;
      expect(completed.isCompleted, isTrue);
      expect(
        state.items
            .singleWhere((storedItem) => storedItem.id == item.id)
            .currentStock,
        3,
      );
      expect(
        state.movements.where(
          (movement) =>
              movement.type == StockMovementType.adjustment &&
              movement.reason == 'count correction',
        ),
        hasLength(1),
      );
      expect(state.stockCountSessions.single.isCompleted, isTrue);
    },
  );
}

StorageItem _item(String name) {
  return StorageItem(
    name: name,
    category: 'General',
    location: 'Shelf',
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

class _MemoryStorageRepository implements StorageRepository {
  final List<StorageItem> items = [];
  final List<StockMovement> movements = [];
  final List<StorageLocation> locations = [];
  final List<StockCountSession> stockCountSessions = [];
  bool failNextUpdate = false;

  _MemoryStorageRepository() {
    locations.addAll([
      StorageLocation(
        id: 'warehouse',
        name: 'Warehouse',
        level: LocationLevel.warehouse,
      ),
      StorageLocation(
        id: 'zone',
        name: 'Zone',
        level: LocationLevel.zone,
        parentId: 'warehouse',
      ),
      StorageLocation(
        id: 'aisle',
        name: 'Aisle',
        level: LocationLevel.aisle,
        parentId: 'zone',
      ),
      StorageLocation(
        id: 'shelf',
        name: 'Shelf',
        level: LocationLevel.shelf,
        parentId: 'aisle',
      ),
      StorageLocation(
        id: 'bin',
        name: 'Bin',
        level: LocationLevel.bin,
        parentId: 'shelf',
      ),
    ]);
  }

  String get binId => 'bin';

  @override
  Future<List<StorageItem>> getItems() async {
    final paths = {
      for (final location in locations)
        location.id: locationPath(location, locations),
    };
    return items.where((item) => item.isActive).map((item) {
      final stock = _stockByLocation(item.id);
      if (item.defaultLocationId != null) {
        stock.putIfAbsent(item.defaultLocationId!, () => 0);
      }
      return item.withLocationStock(stock: stock, paths: paths);
    }).toList();
  }

  @override
  Future<List<StockMovement>> getMovements({
    String? itemId,
    StockMovementType? type,
    DateTime? fromDate,
    DateTime? toDate,
    String? locationId,
  }) async {
    return movements.where((movement) {
      if (itemId != null && movement.itemId != itemId) return false;
      if (type != null && movement.type != type) return false;
      if (fromDate != null && movement.createdAt.isBefore(fromDate)) {
        return false;
      }
      if (toDate != null && movement.createdAt.isAfter(toDate)) return false;
      if (locationId != null &&
          movement.fromLocationId != locationId &&
          movement.toLocationId != locationId) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<StorageLocation>> getLocations({
    bool includeArchived = false,
  }) async {
    return locations
        .where((location) => includeArchived || location.isActive)
        .toList();
  }

  @override
  Future<List<StockBatchBalance>> getBatchBalances({
    String? itemId,
    String? locationId,
  }) async => deriveStockBatchBalances(movements)
      .where(
        (batch) =>
            (itemId == null || batch.itemId == itemId) &&
            (locationId == null || batch.locationId == locationId),
      )
      .toList();

  @override
  Future<List<StockCountSession>> getStockCountSessions() async =>
      List.of(stockCountSessions);

  @override
  Future<StockCountSession> beginStockCount({
    String? locationId,
    required String createdBy,
  }) async {
    final lines = <StockCountLine>[];
    for (final item in items.where((item) => item.isActive)) {
      for (final entry in _stockByLocation(item.id).entries) {
        final location = locations.singleWhere(
          (value) => value.id == entry.key,
        );
        if (entry.value > 0 &&
            _isInsideCountScope(location, locationId, locations)) {
          lines.add(
            StockCountLine(
              itemId: item.id,
              locationId: location.id,
              systemQuantity: entry.value,
            ),
          );
        }
      }
    }
    final session = StockCountSession(
      locationId: locationId,
      lines: lines,
      createdBy: createdBy,
    );
    stockCountSessions.add(session);
    return session;
  }

  @override
  Future<StockCountSession> addStockCountLine(
    String sessionId,
    String itemId,
    String locationId,
  ) async {
    final index = stockCountSessions.indexWhere(
      (session) => session.id == sessionId,
    );
    final session = stockCountSessions[index];
    final line = StockCountLine(
      itemId: itemId,
      locationId: locationId,
      systemQuantity: _stockByLocation(itemId)[locationId] ?? 0,
    );
    final updated = session.copyWith(lines: [...session.lines, line]);
    stockCountSessions[index] = updated;
    return updated;
  }

  @override
  Future<void> saveStockCountSession(StockCountSession session) async {
    final index = stockCountSessions.indexWhere(
      (stored) => stored.id == session.id,
    );
    stockCountSessions[index] = session;
  }

  @override
  Future<StockCountSession> completeStockCount(
    String sessionId, {
    required String createdBy,
  }) async {
    final index = stockCountSessions.indexWhere(
      (session) => session.id == sessionId,
    );
    final session = stockCountSessions[index];
    for (var lineIndex = 0; lineIndex < session.lines.length; lineIndex++) {
      final line = session.lines[lineIndex];
      final difference = line.countedQuantity! - line.systemQuantity;
      if (difference == 0) continue;
      final item = items.singleWhere((value) => value.id == line.itemId);
      movements.add(
        StockMovement(
          id: 'count-$sessionId-$lineIndex',
          itemId: item.id,
          fromLocationId: difference < 0 ? line.locationId : null,
          toLocationId: difference > 0 ? line.locationId : null,
          type: StockMovementType.adjustment,
          quantity: difference.abs(),
          unit: item.unitOfMeasure,
          reason: 'count correction',
          createdBy: createdBy,
        ),
      );
    }
    final completed = session.copyWith(completedAt: DateTime.now().toUtc());
    stockCountSessions[index] = completed;
    return completed;
  }

  @override
  Future<void> addItem(
    StorageItem item, {
    required int openingStock,
    required String locationId,
    String createdBy = 'Local user',
  }) async {
    items.insert(0, item.copyWith(defaultLocationId: locationId));
    if (openingStock > 0) {
      movements.add(
        StockMovement(
          itemId: item.id,
          locationId: locationId,
          type: StockMovementType.openingBalance,
          quantity: openingStock,
          unit: item.unitOfMeasure,
          reason: 'Opening balance',
          createdBy: createdBy,
        ),
      );
    }
  }

  @override
  Future<void> updateItem(StorageItem item) async {
    if (failNextUpdate) {
      failNextUpdate = false;
      // Deliberate test failure; the debugger may pause here in Debug Test mode.
      throw const StoragePersistenceException(
        'Could not update the item.',
        'simulated failure',
      );
    }
    final index = items.indexWhere((storedItem) => storedItem.id == item.id);
    if (index < 0) throw StateError('Storage item does not exist.');
    items[index] = item.copyWith(
      defaultLocationId:
          item.defaultLocationId ?? items[index].defaultLocationId,
    );
  }

  @override
  Future<StorageItem> changeStock(
    String itemId,
    String locationId,
    int delta, {
    String createdBy = 'Local user',
  }) async {
    final item = items.singleWhere((storedItem) => storedItem.id == itemId);
    final currentStock = _stockByLocation(itemId)[locationId] ?? 0;
    if (currentStock + delta < 0) {
      throw const InsufficientStockException('Stock cannot go below zero.');
    }
    movements.add(
      StockMovement(
        itemId: itemId,
        locationId: locationId,
        type: delta > 0
            ? StockMovementType.inStock
            : StockMovementType.outStock,
        quantity: delta.abs(),
        unit: item.unitOfMeasure,
        reason: 'Quick stock update',
        createdBy: createdBy,
      ),
    );
    return (await getItems()).singleWhere(
      (storedItem) => storedItem.id == itemId,
    );
  }

  @override
  Future<void> recordMovement(StockMovement movement) async {
    final item = items.singleWhere(
      (storedItem) => storedItem.id == movement.itemId,
    );
    final fromLocationId = movement.fromLocationId;
    if (fromLocationId != null &&
        (_stockByLocation(item.id)[fromLocationId] ?? 0) < movement.quantity) {
      throw const InsufficientStockException('Stock cannot go below zero.');
    }
    movements.add(movement);
  }

  @override
  Future<void> addLocation(StorageLocation location) async {
    locations.add(location);
  }

  @override
  Future<void> updateLocation(StorageLocation location) async {
    final index = locations.indexWhere((stored) => stored.id == location.id);
    if (index < 0) throw StateError('Storage location does not exist.');
    locations[index] = location;
  }

  @override
  Future<void> archiveLocation(String id) async {
    if (locations.any(
      (location) => location.parentId == id && location.isActive,
    )) {
      throw LocationHasActiveChildrenException();
    }
    if ((_stockAtLocation(id)) > 0) {
      throw const LocationHasStockException('Location still contains stock.');
    }
    await _setLocationActive(id, false);
  }

  @override
  Future<void> restoreLocation(String id) async {
    await _setLocationActive(id, true);
  }

  Future<void> _setLocationActive(String id, bool isActive) async {
    final index = locations.indexWhere((location) => location.id == id);
    if (index < 0) throw StateError('Storage location does not exist.');
    locations[index] = locations[index].copyWith(isActive: isActive);
  }

  int _stockAtLocation(String locationId) => movements.fold(
    0,
    (total, movement) => total + movement.quantityAt(locationId),
  );

  Map<String, int> _stockByLocation(String itemId) {
    final totals = <String, int>{};
    for (final movement in movements.where(
      (movement) => movement.itemId == itemId,
    )) {
      for (final locationId in {
        movement.fromLocationId,
        movement.toLocationId,
      }.whereType<String>()) {
        final delta = movement.quantityAt(locationId);
        totals.update(
          locationId,
          (quantity) => quantity + delta,
          ifAbsent: () => delta,
        );
      }
    }

    return totals;
  }
}

bool _isInsideCountScope(
  StorageLocation location,
  String? scopeId,
  List<StorageLocation> locations,
) {
  if (scopeId == null) return true;
  final byId = {for (final value in locations) value.id: value};
  var current = location;
  while (true) {
    if (current.id == scopeId) return true;
    final parentId = current.parentId;
    if (parentId == null) return false;
    final parent = byId[parentId];
    if (parent == null) return false;
    current = parent;
  }
}
