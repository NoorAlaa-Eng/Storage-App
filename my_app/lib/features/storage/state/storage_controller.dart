import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/activity_log_repository.dart';
import '../data/storage_repository.dart';
import '../models/activity_log_entry.dart';
import '../models/stock_batch_balance.dart';
import '../models/stock_count_session.dart';
import '../models/stock_movement.dart';
import '../models/storage_item.dart';
import '../models/storage_location.dart';

final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  throw StateError('StorageRepository must be provided at app startup.');
});

final storageControllerProvider =
    AsyncNotifierProvider<StorageController, StorageState>(
      StorageController.new,
    );

enum StorageSortOption { newest, name, quantity }

extension StorageSortOptionLabel on StorageSortOption {
  String get label => switch (this) {
    StorageSortOption.newest => 'Newest',
    StorageSortOption.name => 'Name A–Z',
    StorageSortOption.quantity => 'Quantity',
  };
}

class StorageState {
  StorageState({
    required Iterable<StorageItem> items,
    Iterable<StockMovement> movements = const [],
    Iterable<StockBatchBalance> batchBalances = const [],
    Iterable<StockCountSession> stockCountSessions = const [],
    Iterable<StorageLocation> locations = const [],
    this.query = '',
    this.selectedTabIndex = 0,
    this.categoryFilter = 'All',
    this.sortOption = StorageSortOption.newest,
  }) : items = List.unmodifiable(items),
       movements = List.unmodifiable(movements),
       batchBalances = List.unmodifiable(batchBalances),
       stockCountSessions = List.unmodifiable(stockCountSessions),
       locations = List.unmodifiable(locations);

  final List<StorageItem> items;
  final List<StockMovement> movements;
  final List<StockBatchBalance> batchBalances;
  final List<StockCountSession> stockCountSessions;
  final List<StorageLocation> locations;
  final String query;
  final int selectedTabIndex;
  final String categoryFilter;
  final StorageSortOption sortOption;

  List<StorageItem> get filteredItems {
    final normalizedQuery = query.trim().toLowerCase();
    final result = items.where((item) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          item.name.toLowerCase().contains(normalizedQuery) ||
          item.category.toLowerCase().contains(normalizedQuery) ||
          item.location.toLowerCase().contains(normalizedQuery) ||
          item.notes.toLowerCase().contains(normalizedQuery);
      final matchesCategory =
          categoryFilter == 'All' || item.category == categoryFilter;
      return matchesQuery && matchesCategory;
    }).toList();

    switch (sortOption) {
      case StorageSortOption.newest:
        result.sort((left, right) => right.createdAt.compareTo(left.createdAt));
      case StorageSortOption.name:
        result.sort(
          (left, right) =>
              left.name.toLowerCase().compareTo(right.name.toLowerCase()),
        );
      case StorageSortOption.quantity:
        result.sort(
          (left, right) => right.currentStock.compareTo(left.currentStock),
        );
    }
    return result;
  }

  StorageState copyWith({
    Iterable<StorageItem>? items,
    Iterable<StockMovement>? movements,
    Iterable<StockBatchBalance>? batchBalances,
    Iterable<StockCountSession>? stockCountSessions,
    Iterable<StorageLocation>? locations,
    String? query,
    int? selectedTabIndex,
    String? categoryFilter,
    StorageSortOption? sortOption,
  }) {
    return StorageState(
      items: items ?? this.items,
      movements: movements ?? this.movements,
      batchBalances: batchBalances ?? this.batchBalances,
      stockCountSessions: stockCountSessions ?? this.stockCountSessions,
      locations: locations ?? this.locations,
      query: query ?? this.query,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

class StorageController extends AsyncNotifier<StorageState> {
  @override
  Future<StorageState> build() async {
    final repository = ref.watch(storageRepositoryProvider);
    final items = await repository.getItems();
    final movements = await repository.getMovements();
    final batchBalances = await repository.getBatchBalances();
    final stockCountSessions = await repository.getStockCountSessions();
    final locations = await repository.getLocations(includeArchived: true);
    return StorageState(
      items: items,
      movements: movements,
      batchBalances: batchBalances,
      stockCountSessions: stockCountSessions,
      locations: locations,
    );
  }

  void setQuery(String query) {
    state = AsyncData(state.requireValue.copyWith(query: query));
  }

  void setCategoryFilter(String category) {
    state = AsyncData(state.requireValue.copyWith(categoryFilter: category));
  }

  void setSortOption(StorageSortOption sortOption) {
    state = AsyncData(state.requireValue.copyWith(sortOption: sortOption));
  }

  void selectTab(int index) {
    state = AsyncData(state.requireValue.copyWith(selectedTabIndex: index));
  }

  Future<void> refreshItems() async {
    final repository = ref.read(storageRepositoryProvider);
    final items = await repository.getItems();
    final movements = await repository.getMovements();
    final batchBalances = await repository.getBatchBalances();
    final stockCountSessions = await repository.getStockCountSessions();
    final currentState = state.requireValue;
    state = AsyncData(
      currentState.copyWith(
        items: items,
        movements: movements,
        batchBalances: batchBalances,
        stockCountSessions: stockCountSessions,
      ),
    );
  }

  Future<void> recordMovement(StockMovement movement) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.recordMovement(movement);
    await _logActivity(
      action: 'Recorded movement',
      entityType: 'Stock movement',
      entityId: movement.id,
      summary:
          '${movement.type.label}: ${movement.quantity} '
          '${movement.unit.label} for ${_itemName(movement.itemId)} '
          '(${movement.reason})',
      actor: movement.createdBy,
      occurredAt: movement.createdAt,
    );
    final items = await repository.getItems();
    final movements = await repository.getMovements();
    final batchBalances = await repository.getBatchBalances();
    state = AsyncData(
      state.requireValue.copyWith(
        items: items,
        movements: movements,
        batchBalances: batchBalances,
      ),
    );
  }

  Future<StockCountSession> beginStockCount({
    String? locationId,
    required String createdBy,
  }) async {
    final repository = ref.read(storageRepositoryProvider);
    final session = await repository.beginStockCount(
      locationId: locationId,
      createdBy: createdBy,
    );
    await _logActivity(
      action: 'Started stock count',
      entityType: 'Stock count',
      entityId: session.id,
      summary: session.locationId == null
          ? 'Started a stock count for the entire warehouse.'
          : 'Started a stock count for location ${session.locationId}.',
    );
    state = AsyncData(
      state.requireValue.copyWith(
        stockCountSessions: await repository.getStockCountSessions(),
      ),
    );
    return session;
  }

  Future<StockCountSession> addStockCountLine(
    String sessionId,
    String itemId,
    String locationId,
  ) async {
    final repository = ref.read(storageRepositoryProvider);
    final session = await repository.addStockCountLine(
      sessionId,
      itemId,
      locationId,
    );
    await _logActivity(
      action: 'Added count line',
      entityType: 'Stock count',
      entityId: session.id,
      summary: 'Added ${_itemName(itemId)} at location $locationId.',
    );
    state = AsyncData(
      state.requireValue.copyWith(
        stockCountSessions: await repository.getStockCountSessions(),
      ),
    );
    return session;
  }

  Future<void> saveStockCountSession(StockCountSession session) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.saveStockCountSession(session);
    await _logActivity(
      action: 'Updated stock count',
      entityType: 'Stock count',
      entityId: session.id,
      summary:
          'Saved progress for ${session.completedLineCount} counted line(s).',
    );
    state = AsyncData(
      state.requireValue.copyWith(
        stockCountSessions: await repository.getStockCountSessions(),
      ),
    );
  }

  Future<StockCountSession> completeStockCount(
    String sessionId, {
    required String createdBy,
  }) async {
    final repository = ref.read(storageRepositoryProvider);
    final completed = await repository.completeStockCount(
      sessionId,
      createdBy: createdBy,
    );
    await _logActivity(
      action: 'Completed stock count',
      entityType: 'Stock count',
      entityId: completed.id,
      summary: 'Confirmed ${completed.lines.length} counted line(s).',
      actor: createdBy,
      occurredAt: completed.completedAt,
    );
    final currentState = state.requireValue;
    state = AsyncData(
      currentState.copyWith(
        items: await repository.getItems(),
        movements: await repository.getMovements(),
        batchBalances: await repository.getBatchBalances(),
        stockCountSessions: await repository.getStockCountSessions(),
      ),
    );
    return completed;
  }

  Future<void> addItem(
    StorageItem item, {
    required int openingStock,
    required String locationId,
  }) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.addItem(
      item,
      openingStock: openingStock,
      locationId: locationId,
      createdBy: ref.read(currentActorProvider),
    );
    await _logActivity(
      action: 'Added item',
      entityType: 'Item',
      entityId: item.id,
      summary: 'Added ${item.name} (SKU ${item.sku}).',
    );

    final currentState = state.requireValue;
    state = AsyncData(
      currentState.copyWith(
        items: await repository.getItems(),
        movements: await repository.getMovements(),
        batchBalances: await repository.getBatchBalances(),
      ),
    );
  }

  Future<void> updateItem(StorageItem item) async {
    final currentState = state.requireValue;
    final originalItem = currentState.items
        .where((storedItem) => storedItem.id == item.id)
        .firstOrNull;
    if (originalItem == null) {
      throw StateError('Cannot update a storage item that is not in state.');
    }

    final updatedItem = item.copyWith(
      defaultLocationId:
          item.defaultLocationId ?? originalItem.defaultLocationId,
      updatedAt: DateTime.now().toUtc(),
    );
    final repository = ref.read(storageRepositoryProvider);
    await repository.updateItem(updatedItem);
    await _logActivity(
      action: 'Edited item',
      entityType: 'Item',
      entityId: updatedItem.id,
      summary: 'Updated ${updatedItem.name} (SKU ${updatedItem.sku}).',
    );

    state = AsyncData(
      currentState.copyWith(
        items: await repository.getItems(),
        batchBalances: await repository.getBatchBalances(),
      ),
    );
  }

  Future<StorageItem> archiveItem(String id) async {
    final currentState = state.requireValue;
    final item = currentState.items.firstWhere(
      (storedItem) => storedItem.id == id,
      orElse: () => throw StateError('Cannot archive an unknown item.'),
    );
    final archivedItem = item.copyWith(
      isActive: false,
      updatedAt: DateTime.now().toUtc(),
    );
    await ref.read(storageRepositoryProvider).updateItem(archivedItem);
    await _logActivity(
      action: 'Archived item',
      entityType: 'Item',
      entityId: id,
      summary: 'Archived ${item.name}.',
    );
    state = AsyncData(
      currentState.copyWith(
        items: currentState.items.where((storedItem) => storedItem.id != id),
      ),
    );
    return item;
  }

  Future<void> restoreItem(StorageItem item) async {
    if (state.requireValue.items.any(
      (storedItem) => storedItem.id == item.id,
    )) {
      throw StateError('This storage item is already present.');
    }

    final restoredItem = item.copyWith(
      isActive: true,
      updatedAt: DateTime.now().toUtc(),
    );
    await ref.read(storageRepositoryProvider).updateItem(restoredItem);
    await _logActivity(
      action: 'Restored item',
      entityType: 'Item',
      entityId: item.id,
      summary: 'Restored ${item.name}.',
    );
    final currentState = state.requireValue;
    state = AsyncData(
      currentState.copyWith(
        items: await ref.read(storageRepositoryProvider).getItems(),
      ),
    );
  }

  Future<StorageItem> adjustStock(
    String itemId,
    String locationId,
    int delta, {
    String createdBy = 'Local user',
  }) async {
    final currentState = state.requireValue;
    if (!currentState.items.any((storedItem) => storedItem.id == itemId)) {
      throw StateError('Cannot change stock for an unknown item.');
    }
    final repository = ref.read(storageRepositoryProvider);
    final existingMovementIds = (await repository.getMovements(
      itemId: itemId,
    )).map((movement) => movement.id).toSet();
    final updatedItem = await repository.changeStock(
      itemId,
      locationId,
      delta,
      createdBy: createdBy,
    );
    final movement = (await repository.getMovements(
      itemId: itemId,
    )).firstWhere((value) => !existingMovementIds.contains(value.id));
    await _logActivity(
      action: 'Recorded movement',
      entityType: 'Stock movement',
      entityId: movement.id,
      summary:
          '${movement.type.label}: ${movement.quantity} '
          '${movement.unit.label} for ${_itemName(itemId)} '
          '(${movement.reason})',
      actor: createdBy,
      occurredAt: movement.createdAt,
    );
    state = AsyncData(
      currentState.copyWith(
        items: currentState.items.map(
          (storedItem) => storedItem.id == itemId ? updatedItem : storedItem,
        ),
        movements: await repository.getMovements(),
        batchBalances: await repository.getBatchBalances(),
      ),
    );
    return updatedItem;
  }

  Future<void> addLocation(StorageLocation location) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.addLocation(location);
    await _logActivity(
      action: 'Added location',
      entityType: 'Location',
      entityId: location.id,
      summary: 'Added ${location.level.label.toLowerCase()} ${location.name}.',
    );
    await _refreshLocationsAndItems(repository);
  }

  Future<void> updateLocation(StorageLocation location) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.updateLocation(location);
    await _logActivity(
      action: 'Edited location',
      entityType: 'Location',
      entityId: location.id,
      summary:
          'Updated ${location.level.label.toLowerCase()} ${location.name}.',
    );
    await _refreshLocationsAndItems(repository);
  }

  Future<void> archiveLocation(String id) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.archiveLocation(id);
    await _logActivity(
      action: 'Archived location',
      entityType: 'Location',
      entityId: id,
      summary: 'Archived location $id.',
    );
    await _refreshLocationsAndItems(repository);
  }

  Future<void> restoreLocation(String id) async {
    final repository = ref.read(storageRepositoryProvider);
    await repository.restoreLocation(id);
    await _logActivity(
      action: 'Restored location',
      entityType: 'Location',
      entityId: id,
      summary: 'Restored location $id.',
    );
    await _refreshLocationsAndItems(repository);
  }

  Future<void> _refreshLocationsAndItems(StorageRepository repository) async {
    final locations = await repository.getLocations(includeArchived: true);
    final items = await repository.getItems();
    state = AsyncData(
      state.requireValue.copyWith(locations: locations, items: items),
    );
  }

  String _itemName(String itemId) =>
      state.asData?.value.items
          .where((item) => item.id == itemId)
          .firstOrNull
          ?.name ??
      itemId;

  Future<void> _logActivity({
    required String action,
    required String entityType,
    required String entityId,
    required String summary,
    String? actor,
    DateTime? occurredAt,
  }) {
    return ref
        .read(activityLogRepositoryProvider)
        .record(
          ActivityLogEntry(
            actor: actor ?? ref.read(currentActorProvider),
            action: action,
            entityType: entityType,
            entityId: entityId,
            summary: summary,
            occurredAt: occurredAt,
          ),
        );
  }
}
