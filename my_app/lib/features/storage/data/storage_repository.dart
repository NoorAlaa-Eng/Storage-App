import 'dart:convert';
import 'dart:io';

import 'package:hive_ce/hive.dart';

import '../models/stock_movement.dart';
import '../models/stock_batch_balance.dart';
import '../models/stock_count_session.dart';
import '../models/storage_item.dart';
import '../models/storage_location.dart';

abstract interface class StorageRepository {
  Future<List<StorageItem>> getItems();

  Future<List<StockMovement>> getMovements({
    String? itemId,
    StockMovementType? type,
    DateTime? fromDate,
    DateTime? toDate,
    String? locationId,
  });

  Future<List<StorageLocation>> getLocations({bool includeArchived = false});

  Future<List<StockBatchBalance>> getBatchBalances({
    String? itemId,
    String? locationId,
  });

  Future<List<StockCountSession>> getStockCountSessions();

  Future<StockCountSession> beginStockCount({
    String? locationId,
    required String createdBy,
  });

  Future<StockCountSession> addStockCountLine(
    String sessionId,
    String itemId,
    String locationId,
  );

  Future<void> saveStockCountSession(StockCountSession session);

  Future<StockCountSession> completeStockCount(
    String sessionId, {
    required String createdBy,
  });

  Future<void> addItem(
    StorageItem item, {
    required int openingStock,
    required String locationId,
    String createdBy = 'Local user',
  });

  Future<void> updateItem(StorageItem item);

  Future<StorageItem> changeStock(
    String itemId,
    String locationId,
    int delta, {
    String createdBy = 'Local user',
  });

  Future<void> recordMovement(StockMovement movement);

  Future<void> addLocation(StorageLocation location);

  Future<void> updateLocation(StorageLocation location);

  Future<void> archiveLocation(String id);

  Future<void> restoreLocation(String id);
}

class HiveStorageRepository implements StorageRepository {
  HiveStorageRepository(
    this._itemsBox,
    this._movementsBox,
    this._locationsBox, [
    this._stockCountSessionsBox,
  ]);

  final Box<String> _itemsBox;
  final Box<String> _movementsBox;
  final Box<String> _locationsBox;
  final Box<String>? _stockCountSessionsBox;
  final Map<String, String> _memoryCountSessions = {};
  Map<String, Map<String, int>>? _stockCache;

  @override
  Future<List<StorageItem>> getItems() {
    return _withStorageErrors('load', () async {
      await _migrateLegacyData();
      final locations = _allLocations();
      final paths = {
        for (final location in locations)
          location.id: locationPath(location, locations),
      };
      final stockByItem = _stockByItemAndLocation();
      final items =
          _itemsBox.values.map(_decodeItem).where((item) => item.isActive).map((
              item,
            ) {
              final itemStock = Map<String, int>.from(
                stockByItem[item.id] ?? const <String, int>{},
              );
              itemStock.removeWhere((_, quantity) => quantity == 0);
              final defaultLocationId = item.defaultLocationId;
              if (defaultLocationId != null &&
                  locations.any(
                    (location) =>
                        location.id == defaultLocationId &&
                        location.isActive &&
                        location.level == LocationLevel.bin,
                  )) {
                itemStock.putIfAbsent(defaultLocationId, () => 0);
              }
              return item.withLocationStock(stock: itemStock, paths: paths);
            }).toList()
            ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
      return items;
    });
  }

  @override
  Future<List<StockMovement>> getMovements({
    String? itemId,
    StockMovementType? type,
    DateTime? fromDate,
    DateTime? toDate,
    String? locationId,
  }) {
    return _withStorageErrors('load', () async {
      await _migrateLegacyData();
      final movements =
          _movementsBox.values.map(_decodeMovement).where((movement) {
              if (itemId != null && movement.itemId != itemId) return false;
              if (type != null && movement.type != type) return false;
              if (fromDate != null && movement.createdAt.isBefore(fromDate)) {
                return false;
              }
              if (toDate != null && movement.createdAt.isAfter(toDate)) {
                return false;
              }
              if (locationId != null &&
                  movement.fromLocationId != locationId &&
                  movement.toLocationId != locationId) {
                return false;
              }
              return true;
            }).toList()
            ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
      return movements;
    });
  }

  @override
  Future<List<StorageLocation>> getLocations({bool includeArchived = false}) {
    return _withStorageErrors('load', () async {
      await _migrateLegacyData();
      return _allLocations()
          .where((location) => includeArchived || location.isActive)
          .toList();
    });
  }

  @override
  Future<List<StockBatchBalance>> getBatchBalances({
    String? itemId,
    String? locationId,
  }) {
    return _withStorageErrors('load', () async {
      await _migrateLegacyData();
      return deriveStockBatchBalances(_movementsBox.values.map(_decodeMovement))
          .where(
            (batch) =>
                batch.quantity > 0 &&
                (itemId == null || batch.itemId == itemId) &&
                (locationId == null || batch.locationId == locationId),
          )
          .toList();
    });
  }

  @override
  Future<List<StockCountSession>> getStockCountSessions() {
    return _withStorageErrors('load', () async {
      return _countSessionValues().map(_decodeStockCountSession).toList()
        ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
    });
  }

  @override
  Future<StockCountSession> beginStockCount({
    String? locationId,
    required String createdBy,
  }) {
    return _withStorageErrors('save', () async {
      await _migrateLegacyData();
      final locations = _allLocations();
      if (locationId != null) {
        final scope = _findLocation(locationId);
        if (!scope.isActive) {
          throw StateError('Choose an active location for the stock count.');
        }
      }

      final binIds = locations
          .where(
            (location) =>
                location.isActive &&
                location.level == LocationLevel.bin &&
                _isWithinCountScope(location, locationId, locations),
          )
          .map((location) => location.id)
          .toSet();
      final lines = <StockCountLine>[];
      for (final itemEntry in _stockByItemAndLocation().entries) {
        final itemJson = _itemsBox.get(itemEntry.key);
        if (itemJson == null || !_decodeItem(itemJson).isActive) continue;
        for (final entry in itemEntry.value.entries) {
          if (binIds.contains(entry.key) && entry.value > 0) {
            lines.add(
              StockCountLine(
                itemId: itemEntry.key,
                locationId: entry.key,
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
        movementCountAtStart: _movementsBox.length,
      );
      await _writeStockCountSession(session);
      return session;
    });
  }

  @override
  Future<StockCountSession> addStockCountLine(
    String sessionId,
    String itemId,
    String locationId,
  ) {
    return _withStorageErrors('save', () async {
      await _migrateLegacyData();
      final session = _findStockCountSession(sessionId);
      _ensureCountSessionOpen(session);
      final item = _findItem(itemId);
      if (!item.isActive) {
        throw StateError('Archived items cannot be added to a stock count.');
      }
      await _validateActiveBin(locationId);
      final locations = _allLocations();
      final bin = _findLocation(locationId);
      if (!_isWithinCountScope(bin, session.locationId, locations)) {
        throw StateError('Choose a bin inside this stock count location.');
      }
      if (session.lines.any(
        (line) => line.itemId == itemId && line.locationId == locationId,
      )) {
        throw StateError('This item and bin are already in the stock count.');
      }

      final line = StockCountLine(
        itemId: itemId,
        locationId: locationId,
        systemQuantity: _stockByItemAndLocation()[itemId]?[locationId] ?? 0,
      );
      final updated = session.copyWith(lines: [...session.lines, line]);
      await _writeStockCountSession(updated);
      return updated;
    });
  }

  @override
  Future<void> saveStockCountSession(StockCountSession session) {
    return _withStorageErrors('save', () async {
      final stored = _findStockCountSession(session.id);
      _ensureCountSessionOpen(stored);
      _validateCountLines(session.lines);
      if (session.locationId != stored.locationId ||
          session.createdAt != stored.createdAt ||
          session.createdBy != stored.createdBy ||
          session.movementCountAtStart != stored.movementCountAtStart ||
          session.isCompleted ||
          session.lines.length != stored.lines.length) {
        throw ArgumentError('Only counted quantities can be changed.');
      }
      for (var index = 0; index < stored.lines.length; index++) {
        final original = stored.lines[index];
        final updated = session.lines[index];
        if (updated.itemId != original.itemId ||
            updated.locationId != original.locationId ||
            updated.systemQuantity != original.systemQuantity) {
          throw ArgumentError('The stock count snapshot cannot be changed.');
        }
      }
      await _writeStockCountSession(session);
    });
  }

  @override
  Future<StockCountSession> completeStockCount(
    String sessionId, {
    required String createdBy,
  }) {
    return _withStorageErrors('save', () async {
      await _migrateLegacyData();
      final session = _findStockCountSession(sessionId);
      _ensureCountSessionOpen(session);
      _validateCountLines(session.lines);
      if (session.lines.any((line) => line.countedQuantity == null)) {
        throw StateError('Enter a counted quantity for every stock line.');
      }
      if (_movementsBox.length != session.movementCountAtStart) {
        throw StateError(
          'Stock movements were recorded while this count was open. '
          'Start a fresh count before confirming.',
        );
      }

      final stockByItem = _stockByItemAndLocation();
      for (final line in session.lines) {
        final current = stockByItem[line.itemId]?[line.locationId] ?? 0;
        if (current != line.systemQuantity) {
          throw StateError(
            'Stock changed for ${_findItem(line.itemId).name} while this '
            'count was open. Refresh the count before confirming.',
          );
        }
      }

      final movements = <StockMovement>[];
      var movementIndex = 0;
      for (final line in session.lines) {
        final difference = line.countedQuantity! - line.systemQuantity;
        if (difference == 0) continue;
        final item = _findItem(line.itemId);
        if (difference > 0) {
          movements.add(
            StockMovement(
              id: _countMovementId(session, line, movementIndex++),
              itemId: item.id,
              toLocationId: line.locationId,
              type: StockMovementType.adjustment,
              quantity: difference,
              unit: item.unitOfMeasure,
              reason: 'count correction',
              note: 'Stock count ${session.id}',
              createdBy: createdBy,
            ),
          );
          continue;
        }

        var remaining = -difference;
        final batches = await getBatchBalances(
          itemId: item.id,
          locationId: line.locationId,
        );
        for (final batch in batches) {
          if (remaining == 0) break;
          final quantity = batch.quantity < remaining
              ? batch.quantity
              : remaining;
          movements.add(
            StockMovement(
              id: _countMovementId(session, line, movementIndex++),
              itemId: item.id,
              fromLocationId: line.locationId,
              type: StockMovementType.adjustment,
              quantity: quantity,
              unit: item.unitOfMeasure,
              reason: 'count correction',
              batchNumber: batch.batchNumber,
              batchReceivedAt: batch.receivedAt,
              expiryDate: batch.expiryDate,
              note: 'Stock count ${session.id}',
              createdBy: createdBy,
            ),
          );
          remaining -= quantity;
        }
        if (remaining > 0) {
          throw InsufficientStockException(
            'Not enough recorded batch stock to apply the count for '
            '${item.name}.',
          );
        }
      }

      final recordedMovementIds = <String>[];
      try {
        for (final movement in movements) {
          await recordMovement(movement);
          recordedMovementIds.add(movement.id);
        }
        final completed = session.copyWith(completedAt: DateTime.now().toUtc());
        await _writeStockCountSession(completed);
        return completed;
      } on Object {
        for (final id in recordedMovementIds) {
          await _movementsBox.delete(id);
        }
        _stockCache = null;
        rethrow;
      }
    });
  }

  @override
  Future<void> addItem(
    StorageItem item, {
    required int openingStock,
    required String locationId,
    String createdBy = 'Local user',
  }) {
    return _withStorageErrors('save', () async {
      if (openingStock < 0) {
        throw ArgumentError.value(openingStock, 'openingStock');
      }
      await _migrateLegacyData();
      if (_itemsBox.containsKey(item.id)) {
        throw StateError('A storage item with this ID already exists.');
      }
      await _validateActiveBin(locationId);
      await _ensureUniqueSku(item);
      await _ensureUniqueBarcode(item);

      final storedItem = item.copyWith(defaultLocationId: locationId);
      await _itemsBox.put(item.id, jsonEncode(storedItem.toJson()));
      if (openingStock == 0) return;

      final movement = StockMovement(
        itemId: item.id,
        locationId: locationId,
        type: StockMovementType.openingBalance,
        quantity: openingStock,
        unit: item.unitOfMeasure,
        reason: 'Opening balance',
        createdBy: createdBy,
      );
      try {
        await _movementsBox.put(movement.id, jsonEncode(movement.toJson()));
        _applyMovementToStockCache(movement);
      } on Object {
        await _itemsBox.delete(item.id);
        rethrow;
      }
    });
  }

  @override
  Future<void> updateItem(StorageItem item) {
    return _withStorageErrors('update', () async {
      await _migrateLegacyData();
      if (!_itemsBox.containsKey(item.id)) {
        throw StateError('Cannot update a storage item that does not exist.');
      }
      final existing = _findItem(item.id);
      final defaultLocationId = item.defaultLocationId;
      if (defaultLocationId == null) {
        throw StateError('An item must have a default bin location.');
      }
      if (defaultLocationId != existing.defaultLocationId) {
        await _validateActiveBin(defaultLocationId);
      }
      await _ensureUniqueSku(item, exceptId: item.id);
      await _ensureUniqueBarcode(item, exceptId: item.id);
      await _itemsBox.put(item.id, jsonEncode(item.toJson()));
    });
  }

  @override
  Future<StorageItem> changeStock(
    String itemId,
    String locationId,
    int delta, {
    String createdBy = 'Local user',
  }) {
    return _withStorageErrors('update', () async {
      if (delta == 0) throw ArgumentError.value(delta, 'delta');
      await _migrateLegacyData();
      final item = _findItem(itemId);
      if (delta > 0) {
        await recordMovement(
          StockMovement(
            itemId: itemId,
            locationId: locationId,
            type: StockMovementType.inStock,
            quantity: delta,
            unit: item.unitOfMeasure,
            reason: 'Quick stock update',
            createdBy: createdBy,
          ),
        );
      } else {
        var remaining = delta.abs();
        final batches =
            deriveStockBatchBalances(
              _movementsBox.values.map(_decodeMovement),
            ).where(
              (batch) =>
                  batch.itemId == itemId && batch.locationId == locationId,
            );
        final available = batches.fold<int>(
          0,
          (total, batch) => total + batch.quantity,
        );
        if (available < remaining) {
          throw InsufficientStockException(
            'Not enough stock in the selected source location. '
            'Available: $available ${item.unitOfMeasure.label}.',
          );
        }
        for (final batch in batches) {
          if (remaining == 0) break;
          final quantity = batch.quantity < remaining
              ? batch.quantity
              : remaining;
          await recordMovement(
            StockMovement(
              itemId: itemId,
              fromLocationId: locationId,
              type: StockMovementType.outStock,
              quantity: quantity,
              unit: item.unitOfMeasure,
              reason: 'Quick stock update',
              batchNumber: batch.batchNumber,
              expiryDate: batch.expiryDate,
              batchReceivedAt: batch.receivedAt,
              createdBy: createdBy,
            ),
          );
          remaining -= quantity;
        }
      }
      return (await getItems()).singleWhere(
        (storedItem) => storedItem.id == itemId,
      );
    });
  }

  @override
  Future<void> recordMovement(StockMovement movement) {
    return _withStorageErrors('save', () async {
      await _migrateLegacyData();
      final item = _findItem(movement.itemId);
      if (!item.isActive) {
        throw StateError('Cannot record stock for an archived item.');
      }
      if (movement.quantity <= 0) {
        throw ArgumentError.value(movement.quantity, 'quantity');
      }
      if (movement.reason.trim().isEmpty) {
        throw ArgumentError.value(movement.reason, 'reason');
      }
      if (movement.unit != item.unitOfMeasure) {
        throw ArgumentError('Movement unit must match the item unit.');
      }
      if (_movementsBox.containsKey(movement.id)) {
        throw StateError('A movement with this ID already exists.');
      }
      _validateBatchExpiry(movement);

      final fromLocationId = movement.fromLocationId;
      final toLocationId = movement.toLocationId;
      switch (movement.type) {
        case StockMovementType.openingBalance:
        case StockMovementType.inStock:
          if (fromLocationId != null || toLocationId == null) {
            throw ArgumentError('An IN movement needs a destination bin only.');
          }
        case StockMovementType.outStock:
          if (fromLocationId == null || toLocationId != null) {
            throw ArgumentError('An OUT movement needs a source bin only.');
          }
        case StockMovementType.transfer:
          if (fromLocationId == null ||
              toLocationId == null ||
              fromLocationId == toLocationId) {
            throw ArgumentError(
              'A transfer needs different source and destination bins.',
            );
          }
        case StockMovementType.adjustment:
          final hasOneLocation =
              (fromLocationId == null) != (toLocationId == null);
          if (!hasOneLocation) {
            throw ArgumentError(
              'An adjustment needs exactly one source or destination bin.',
            );
          }
          if (!stockAdjustmentReasons.contains(movement.reason.toLowerCase())) {
            throw ArgumentError('Choose a valid stock adjustment reason.');
          }
      }

      if (fromLocationId != null) {
        await _validateActiveBin(fromLocationId);
      }
      if (toLocationId != null) await _validateActiveBin(toLocationId);

      final stockByLocation = _stockByItemAndLocation()[movement.itemId] ?? {};
      if (fromLocationId != null &&
          (stockByLocation[fromLocationId] ?? 0) < movement.quantity) {
        throw InsufficientStockException(
          'Not enough stock in the selected source location. '
          'Available: ${stockByLocation[fromLocationId] ?? 0} '
          '${item.unitOfMeasure.label}.',
        );
      }
      if (fromLocationId != null) {
        final availableInBatch =
            deriveStockBatchBalances(_movementsBox.values.map(_decodeMovement))
                .where(
                  (batch) =>
                      batch.itemId == movement.itemId &&
                      batch.locationId == fromLocationId &&
                      batch.batchNumber == movement.batchNumber &&
                      (movement.batchNumber != null ||
                          batch.expiryDate == movement.expiryDate),
                )
                .fold<int>(0, (total, batch) => total + batch.quantity);
        if (availableInBatch < movement.quantity) {
          throw InsufficientStockException(
            movement.batchNumber == null
                ? 'Not enough untracked stock in the selected source location. '
                      'Available: $availableInBatch ${item.unitOfMeasure.label}.'
                : 'Not enough stock in batch ${movement.batchNumber}. '
                      'Available: $availableInBatch '
                      '${item.unitOfMeasure.label}.',
          );
        }
      }

      await _movementsBox.put(movement.id, jsonEncode(movement.toJson()));
      _applyMovementToStockCache(movement);
    });
  }

  @override
  Future<void> addLocation(StorageLocation location) {
    return _withStorageErrors('save', () async {
      await _migrateLegacyData();
      if (_locationsBox.containsKey(location.id)) {
        throw StateError('A location with this ID already exists.');
      }
      await _validateLocationParent(location);
      _ensureUniqueLocationName(location);
      await _locationsBox.put(location.id, jsonEncode(location.toJson()));
    });
  }

  @override
  Future<void> updateLocation(StorageLocation location) {
    return _withStorageErrors('update', () async {
      await _migrateLegacyData();
      final existing = _findLocation(location.id);
      if (!existing.isActive) {
        throw StateError('An archived location cannot be edited.');
      }
      if (location.level != existing.level ||
          location.parentId != existing.parentId) {
        throw ArgumentError(
          'A location cannot be moved to another level or parent.',
        );
      }
      if (location.name.trim().isEmpty) {
        throw ArgumentError.value(location.name, 'name');
      }
      await _validateLocationParent(location);
      _ensureUniqueLocationName(location, exceptId: location.id);
      final updated = location.copyWith(updatedAt: DateTime.now().toUtc());
      await _locationsBox.put(updated.id, jsonEncode(updated.toJson()));
    });
  }

  @override
  Future<void> archiveLocation(String id) {
    return _withStorageErrors('update', () async {
      await _migrateLegacyData();
      final location = _findLocation(id);
      if (!location.isActive) return;
      final hasActiveChildren = _allLocations().any(
        (child) => child.parentId == id && child.isActive,
      );
      if (hasActiveChildren) throw LocationHasActiveChildrenException();

      if (location.level == LocationLevel.bin &&
          (_stockByLocation()[id] ?? 0) > 0) {
        throw LocationHasStockException(
          'Move or issue the remaining stock before archiving this bin.',
        );
      }
      final archived = location.copyWith(
        isActive: false,
        updatedAt: DateTime.now().toUtc(),
      );
      await _locationsBox.put(id, jsonEncode(archived.toJson()));
    });
  }

  @override
  Future<void> restoreLocation(String id) {
    return _withStorageErrors('update', () async {
      await _migrateLegacyData();
      final location = _findLocation(id);
      if (location.isActive) return;
      if (location.parentId != null) {
        final parent = _findLocation(location.parentId!);
        if (!parent.isActive) {
          throw StateError('Restore the parent location first.');
        }
      }
      final restored = location.copyWith(
        isActive: true,
        updatedAt: DateTime.now().toUtc(),
      );
      await _locationsBox.put(id, jsonEncode(restored.toJson()));
    });
  }

  Future<void> _migrateLegacyData() async {
    var movementsChanged = false;
    final defaultBinByItem = <String, String>{};
    for (final entry in _itemsBox.toMap().entries) {
      final json = jsonDecode(entry.value) as Map<String, Object?>;
      final id = json['id'] as String;
      final isCurrentSchema =
          json['schemaVersion'] == 3 &&
          json['defaultLocationId'] is String &&
          _locationsBox.containsKey(json['defaultLocationId']) &&
          !json.containsKey('location');
      if (isCurrentSchema) {
        defaultBinByItem[id] = json['defaultLocationId']! as String;
        continue;
      }

      final legacyQuantity = (json['quantity'] as num?)?.toInt() ?? 0;
      if (legacyQuantity < 0) {
        throw FormatException(
          'Legacy stock for "${json['name']}" cannot be negative.',
        );
      }
      final legacyLocation =
          (json['location'] as String?)?.trim().isNotEmpty == true
          ? (json['location'] as String).trim()
          : 'Unassigned';
      final bin = await _findOrCreateLegacyBin(legacyLocation);
      defaultBinByItem[id] = bin.id;

      json
        ..remove('location')
        ..remove('quantity')
        ..['schemaVersion'] = 3
        ..['defaultLocationId'] = bin.id;
      final migratedItem = StorageItem.fromJson(json);
      if (legacyQuantity > 0 && !_movementsBox.containsKey('opening-$id')) {
        final movement = StockMovement(
          id: 'opening-$id',
          itemId: id,
          locationId: bin.id,
          type: StockMovementType.openingBalance,
          quantity: legacyQuantity,
          unit: migratedItem.unitOfMeasure,
          reason: 'Opening balance',
          createdAt: migratedItem.createdAt,
        );
        await _movementsBox.put(movement.id, jsonEncode(movement.toJson()));
      }
      await _itemsBox.put(
        entry.key as String,
        jsonEncode(migratedItem.toJson()),
      );
    }

    for (final entry in _movementsBox.toMap().entries) {
      final json = jsonDecode(entry.value) as Map<String, Object?>;
      if (json.containsKey('fromLocationId') ||
          json.containsKey('toLocationId')) {
        continue;
      }
      final itemId = json['itemId'] as String;
      final locationId =
          json['locationId'] as String? ?? defaultBinByItem[itemId];
      if (locationId == null) continue;
      final type = StockMovementType.values.firstWhere(
        (type) => type.name == json['type'],
      );
      if (type == StockMovementType.outStock) {
        json['fromLocationId'] = locationId;
      } else {
        json['toLocationId'] = locationId;
      }
      json.remove('locationId');
      await _movementsBox.put(entry.key as String, jsonEncode(json));
      movementsChanged = true;
    }
    if (movementsChanged) _stockCache = null;
  }

  Future<StorageLocation> _findOrCreateLegacyBin(String name) async {
    final known = _allLocations();
    StorageLocation? findChild(
      String? parentId,
      LocationLevel level,
      String childName,
    ) {
      for (final location in known) {
        if (location.parentId == parentId &&
            location.level == level &&
            location.name.toLowerCase() == childName.toLowerCase()) {
          return location;
        }
      }
      return null;
    }

    Future<StorageLocation> ensureChild(
      String? parentId,
      LocationLevel level,
      String childName,
    ) async {
      final found = findChild(parentId, level, childName);
      if (found != null) return found;
      final created = StorageLocation(
        id: 'legacy-${level.name}-${_locationsBox.length}',
        name: childName,
        level: level,
        parentId: parentId,
      );
      await _locationsBox.put(created.id, jsonEncode(created.toJson()));
      known.add(created);
      return created;
    }

    final warehouse = await ensureChild(
      null,
      LocationLevel.warehouse,
      'Legacy warehouse',
    );
    final zone = await ensureChild(
      warehouse.id,
      LocationLevel.zone,
      'Legacy zone',
    );
    final aisle = await ensureChild(
      zone.id,
      LocationLevel.aisle,
      'Legacy aisle',
    );
    final shelf = await ensureChild(
      aisle.id,
      LocationLevel.shelf,
      'Legacy shelf',
    );
    return ensureChild(shelf.id, LocationLevel.bin, name);
  }

  Future<void> _validateLocationParent(StorageLocation location) async {
    if (location.name.trim().isEmpty) {
      throw ArgumentError.value(location.name, 'name');
    }
    if (location.level == LocationLevel.warehouse) {
      if (location.parentId != null) {
        throw ArgumentError('A warehouse cannot have a parent location.');
      }
      return;
    }

    final parentId = location.parentId;
    if (parentId == null) {
      throw ArgumentError('A ${location.level.label} needs a parent.');
    }
    final parent = _findLocation(parentId);
    if (!parent.isActive || parent.level.childLevel != location.level) {
      throw ArgumentError(
        'A ${location.level.label} must be inside an active '
        '${location.level.index > 0 ? LocationLevel.values[location.level.index - 1].label : 'location'}.',
      );
    }
  }

  Future<void> _validateActiveBin(String id) async {
    final bin = _findLocation(id);
    if (bin.level != LocationLevel.bin || !bin.isActive) {
      throw StateError('Choose an active bin location.');
    }
    var parentId = bin.parentId;
    while (parentId != null) {
      final parent = _findLocation(parentId);
      if (!parent.isActive) {
        throw StateError('This bin is inside an archived location.');
      }
      parentId = parent.parentId;
    }
  }

  void _ensureUniqueLocationName(StorageLocation location, {String? exceptId}) {
    final duplicate = _allLocations().any(
      (existing) =>
          existing.id != exceptId &&
          existing.parentId == location.parentId &&
          existing.level == location.level &&
          existing.name.toLowerCase() == location.name.trim().toLowerCase(),
    );
    if (duplicate) {
      throw DuplicateLocationNameException(
        'A ${location.level.label.toLowerCase()} with that name already exists here.',
      );
    }
  }

  Future<void> _ensureUniqueSku(StorageItem item, {String? exceptId}) async {
    for (final encodedItem in _itemsBox.values) {
      final existing = _decodeItem(encodedItem);
      if (existing.id != exceptId &&
          existing.sku.toUpperCase() == item.sku.toUpperCase()) {
        throw DuplicateSkuException(
          'SKU "${item.sku}" is already assigned to another item.',
        );
      }
    }
  }

  Future<void> _ensureUniqueBarcode(
    StorageItem item, {
    String? exceptId,
  }) async {
    final barcode = item.barcode?.toUpperCase();
    if (barcode == null) return;
    for (final encodedItem in _itemsBox.values) {
      final existing = _decodeItem(encodedItem);
      if (existing.id != exceptId &&
          existing.barcode?.toUpperCase() == barcode) {
        throw DuplicateBarcodeException(
          'Barcode "$barcode" is already assigned to another item.',
        );
      }
    }
  }

  List<StorageLocation> _allLocations() {
    return _locationsBox.values.map(_decodeLocation).toList();
  }

  StorageLocation _findLocation(String id) {
    final json = _locationsBox.get(id);
    if (json == null) {
      throw StateError('Cannot find location "$id".');
    }
    return _decodeLocation(json);
  }

  StorageItem _findItem(String id) {
    final json = _itemsBox.get(id);
    if (json == null) {
      throw StateError('Cannot find a storage item with ID "$id".');
    }
    return _decodeItem(json);
  }

  Map<String, Map<String, int>> _stockByItemAndLocation() {
    return _stockCache ??= _rebuildStockCache();
  }

  void _validateBatchExpiry(StockMovement movement) {
    final batchNumber = movement.batchNumber;
    final expiryDate = movement.expiryDate;
    if (batchNumber == null || expiryDate == null) return;
    final inconsistentExpiry = _movementsBox.values
        .map(_decodeMovement)
        .any(
          (existing) =>
              existing.itemId == movement.itemId &&
              existing.batchNumber == batchNumber &&
              existing.expiryDate != null &&
              existing.expiryDate != expiryDate,
        );
    if (inconsistentExpiry) {
      throw ArgumentError(
        'This batch number is already recorded with a different expiry date.',
      );
    }
  }

  Map<String, Map<String, int>> _rebuildStockCache() {
    final totals = <String, Map<String, int>>{};
    for (final value in _movementsBox.values) {
      final movement = _decodeMovement(value);
      final itemStock = totals.putIfAbsent(movement.itemId, () => {});
      for (final locationId in {
        movement.fromLocationId,
        movement.toLocationId,
      }.whereType<String>()) {
        final delta = movement.quantityAt(locationId);
        if (delta == 0) continue;
        itemStock.update(
          locationId,
          (quantity) => quantity + delta,
          ifAbsent: () => delta,
        );
      }
    }
    return totals;
  }

  void _applyMovementToStockCache(StockMovement movement) {
    final cache = _stockCache;
    if (cache == null) return;
    final itemStock = cache.putIfAbsent(movement.itemId, () => {});
    for (final locationId in {
      movement.fromLocationId,
      movement.toLocationId,
    }.whereType<String>()) {
      final delta = movement.quantityAt(locationId);
      if (delta == 0) continue;
      final updated = (itemStock[locationId] ?? 0) + delta;
      if (updated == 0) {
        itemStock.remove(locationId);
      } else {
        itemStock[locationId] = updated;
      }
    }
  }

  Map<String, int> _stockByLocation() {
    final totals = <String, int>{};
    for (final stock in _stockByItemAndLocation().values) {
      for (final entry in stock.entries) {
        totals.update(
          entry.key,
          (quantity) => quantity + entry.value,
          ifAbsent: () => entry.value,
        );
      }
    }
    return totals;
  }

  StorageItem _decodeItem(String json) {
    return StorageItem.fromJson(jsonDecode(json) as Map<String, Object?>);
  }

  StorageLocation _decodeLocation(String json) {
    return StorageLocation.fromJson(jsonDecode(json) as Map<String, Object?>);
  }

  StockCountSession _decodeStockCountSession(String json) {
    return StockCountSession.fromJson(jsonDecode(json) as Map<String, Object?>);
  }

  StockMovement _decodeMovement(String json) {
    return StockMovement.fromJson(jsonDecode(json) as Map<String, Object?>);
  }

  Iterable<String> _countSessionValues() =>
      _stockCountSessionsBox?.values ?? _memoryCountSessions.values;

  StockCountSession _findStockCountSession(String id) {
    final json = _stockCountSessionsBox?.get(id) ?? _memoryCountSessions[id];
    if (json == null) {
      throw StateError('Cannot find stock count session "$id".');
    }
    return _decodeStockCountSession(json);
  }

  Future<void> _writeStockCountSession(StockCountSession session) async {
    final json = jsonEncode(session.toJson());
    final box = _stockCountSessionsBox;
    if (box == null) {
      _memoryCountSessions[session.id] = json;
    } else {
      await box.put(session.id, json);
    }
  }

  void _ensureCountSessionOpen(StockCountSession session) {
    if (session.isCompleted) {
      throw StateError('This stock count has already been completed.');
    }
  }

  void _validateCountLines(Iterable<StockCountLine> lines) {
    final seen = <String>{};
    for (final line in lines) {
      if (line.systemQuantity < 0 ||
          (line.countedQuantity != null && line.countedQuantity! < 0)) {
        throw ArgumentError('Stock count quantities cannot be negative.');
      }
      final key = jsonEncode([line.itemId, line.locationId]);
      if (!seen.add(key)) {
        throw ArgumentError('An item and bin can only appear once per count.');
      }
    }
  }

  bool _isWithinCountScope(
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

  String _countMovementId(
    StockCountSession session,
    StockCountLine line,
    int index,
  ) => 'stock-count-${session.id}-${line.itemId}-${line.locationId}-$index';

  Future<T> _withStorageErrors<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    final itemLabel = operation == 'load' ? 'data' : 'data';
    try {
      return await action();
    } on HiveError catch (error) {
      throw StoragePersistenceException(
        'Could not $operation $itemLabel in local storage.',
        error,
      );
    } on FileSystemException catch (error) {
      throw StoragePersistenceException(
        'Could not $operation $itemLabel on this device.',
        error,
      );
    }
  }
}

class DuplicateSkuException implements Exception {
  const DuplicateSkuException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DuplicateBarcodeException implements Exception {
  const DuplicateBarcodeException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DuplicateLocationNameException implements Exception {
  const DuplicateLocationNameException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocationHasActiveChildrenException implements Exception {
  @override
  String toString() => 'Archive its active child locations first.';
}

class LocationHasStockException implements Exception {
  const LocationHasStockException(this.message);

  final String message;

  @override
  String toString() => message;
}

class InsufficientStockException implements Exception {
  const InsufficientStockException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StoragePersistenceException implements Exception {
  const StoragePersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => message;
}
