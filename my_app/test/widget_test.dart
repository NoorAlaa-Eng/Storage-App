import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/app.dart';
import 'package:my_app/features/auth/data/session_repository.dart';
import 'package:my_app/features/auth/models/app_user.dart';
import 'package:my_app/features/settings/data/settings_repository.dart';
import 'package:my_app/features/settings/models/app_settings.dart';
import 'package:my_app/features/storage/data/party_repository.dart';
import 'package:my_app/features/storage/data/storage_repository.dart';
import 'package:my_app/features/storage/models/stock_movement.dart';
import 'package:my_app/features/storage/models/stock_count_session.dart';
import 'package:my_app/features/storage/models/stock_batch_balance.dart';
import 'package:my_app/features/storage/models/storage_party.dart';
import 'package:my_app/features/storage/models/storage_item.dart';
import 'package:my_app/features/storage/models/storage_location.dart';
import 'package:my_app/features/storage/state/storage_controller.dart';
import 'package:my_app/features/storage/ui/pages/storage_overview_page.dart';
import 'package:my_app/features/storage/ui/pages/storage_items_page.dart';
import 'package:my_app/features/storage/ui/pages/barcode_scanner_page.dart';
import 'package:my_app/features/storage/ui/pages/expiry_tracking_page.dart';
import 'package:my_app/features/storage/ui/pages/stock_movement_form_page.dart';
import 'package:my_app/features/storage/ui/widgets/add_storage_item_sheet.dart';
import 'package:my_app/features/storage/ui/widgets/location_picker_sheet.dart';

void main() {
  testWidgets('Windows barcode scanning falls back to manual entry', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    late Future<String?> scannedBarcode;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => scannedBarcode = scanOrEnterBarcode(context),
              child: const Text('Scan'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('manual-barcode-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'MANUAL-123',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-submit')));
    await tester.pumpAndSettle();

    expect(await scannedBarcode, 'MANUAL-123');
    expect(
      supportsBarcodeCamera(platform: TargetPlatform.android, isWeb: true),
      isFalse,
    );
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('barcode scanner fills the item form manually on Windows', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final repository = _MemoryStorageRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (sheetContext) => AddStorageItemSheet(
                  locations: repository.locations,
                  onScanBarcode: () => scanOrEnterBarcode(sheetContext),
                ),
              ),
              child: const Text('Add item'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scan-item-barcode')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'FIELD-987',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-submit')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('storage-item-barcode')))
          .controller!
          .text,
      'FIELD-987',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('unknown scanned barcode can prefill a new item', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Movements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan barcode'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'UNKNOWN-456',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Unknown barcode'), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-item-from-barcode')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('storage-item-barcode')))
          .controller!
          .text,
      'UNKNOWN-456',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('issue form suggests the earliest-expiry batch', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    final item = StorageItem(
      id: 'milk',
      sku: 'MILK-1',
      name: 'Milk',
      category: 'General',
      location: 'Garage shelf',
    );
    final earlyExpiry = DateTime.utc(2027, 1, 1);
    late StockMovement savedMovement;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: StockMovementFormPage(
          items: [item],
          locations: repository.locations,
          parties: const [],
          batchBalances: [
            StockBatchBalance(
              itemId: item.id,
              locationId: repository.binId,
              batchNumber: 'LOT-LATER',
              expiryDate: DateTime.utc(2027, 2, 1),
              receivedAt: DateTime.utc(2026, 12, 1),
              quantity: 4,
            ),
            StockBatchBalance(
              itemId: item.id,
              locationId: repository.binId,
              batchNumber: 'LOT-EARLY',
              expiryDate: earlyExpiry,
              receivedAt: DateTime.utc(2026, 12, 2),
              quantity: 2,
            ),
          ],
          createdBy: 'nour',
          initialType: StockMovementType.outStock,
          onSave: (movement) async => savedMovement = movement,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('movement-from-location')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Warehouse / Zone / Aisle / Shelf / Garage shelf').last,
    );
    await tester.pumpAndSettle();

    expect(find.text('LOT-EARLY · 2 · exp 2027-01-01'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('movement-quantity')), '2');
    await tester.ensureVisible(find.byKey(const Key('save-movement')));
    await tester.tap(find.byKey(const Key('save-movement')));
    await tester.pumpAndSettle();
    expect(savedMovement.batchNumber, 'LOT-EARLY');
    expect(savedMovement.expiryDate, earlyExpiry);
  });

  testWidgets('expiry page separates soon-to-expire and expired lots', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    final today = DateTime.now();
    final item = StorageItem(
      id: 'food',
      sku: 'FOOD-1',
      name: 'Canned food',
      category: 'General',
      location: 'Garage shelf',
    );
    final location = repository.locations.last;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: ExpiryTrackingPage(
          batches: [
            StockBatchBalance(
              itemId: item.id,
              locationId: location.id,
              batchNumber: 'SOON',
              expiryDate: DateTime(today.year, today.month, today.day + 7),
              receivedAt: DateTime.now().subtract(const Duration(days: 20)),
              quantity: 3,
            ),
            StockBatchBalance(
              itemId: item.id,
              locationId: location.id,
              batchNumber: 'PAST',
              expiryDate: DateTime(today.year, today.month, today.day - 1),
              receivedAt: DateTime.now().subtract(const Duration(days: 50)),
              quantity: 2,
            ),
          ],
          items: [item],
          locations: repository.locations,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Expiring soon (1)'), findsOneWidget);
    expect(find.textContaining('SOON · 3'), findsOneWidget);
    await tester.tap(find.text('Expired (1)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PAST · 2'), findsOneWidget);
    expect(find.textContaining('SOON · 3'), findsNothing);
  });

  testWidgets('overview shows warehouse metrics, charts, and quick receive', (
    WidgetTester tester,
  ) async {
    final today = DateTime.now();
    final item = StorageItem(
      id: 'low-item',
      sku: 'LOW-1',
      name: 'Packing tape',
      category: 'Tools',
      costPrice: 2.5,
      minStock: 3,
    ).withCurrentStock(2);
    final movement = StockMovement(
      id: 'today-receipt',
      itemId: item.id,
      toLocationId: 'bin',
      type: StockMovementType.inStock,
      quantity: 2,
      unit: item.unitOfMeasure,
      reason: 'Supplier receipt',
      createdAt: today,
    );
    var receivedItemId = '';
    var expiryOpened = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Scaffold(
          body: StorageOverviewPage(
            items: [item],
            movements: [movement],
            role: UserRole.admin,
            onOpenActivity: () {},
            batchBalances: [
              StockBatchBalance(
                itemId: item.id,
                locationId: 'bin',
                batchNumber: 'TAPE-LOT',
                expiryDate: DateTime(today.year, today.month, today.day + 5),
                receivedAt: today,
                quantity: 2,
              ),
            ],
            onAdd: () {},
            onLogout: () {},
            onOpenStorage: () {},
            onOpenItem: (_) {},
            onEdit: (_) {},
            onDelete: (_) {},
            onReceiveStock: (selected) => receivedItemId = selected.id,
            onOpenExpiry: () => expiryOpened = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('STOCK VALUE'), findsOneWidget);
    expect(find.text('5.00'), findsOneWidget);
    expect(find.text('EXPIRING SOON'), findsOneWidget);
    expect(find.text("TODAY'S IN"), findsOneWidget);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Review expiry alerts'),
      240,
      scrollable: scrollable,
    );
    await tester.tap(find.text('Review expiry alerts'));
    expect(expiryOpened, isTrue);
    final receiveButton = find.byKey(const Key('receive-low-stock-low-item'));
    await tester.scrollUntilVisible(receiveButton, 240, scrollable: scrollable);
    await tester.tap(receiveButton);
    expect(receivedItemId, item.id);

    await tester.scrollUntilVisible(
      find.byKey(const Key('movement-trend-card')),
      240,
      scrollable: scrollable,
    );
    expect(find.text('Movements · last 14 days'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('category-stock-value-card')),
      240,
      scrollable: scrollable,
    );
    expect(find.text('Stock value by category'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Recent movements'),
      240,
      scrollable: scrollable,
    );
    expect(find.text('Recent movements'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supplier contacts can be selected on a receipt movement', (
    WidgetTester tester,
  ) async {
    final storageRepository = _MemoryStorageRepository();
    final partyRepository = InMemoryPartyRepository();
    await storageRepository.addItem(
      StorageItem(
        id: 'flour',
        sku: 'FLOUR-1',
        name: 'Flour',
        category: 'General',
        location: 'Garage shelf',
      ),
      openingStock: 0,
      locationId: storageRepository.binId,
    );
    await tester.pumpWidget(
      MyApp(
        storageRepository: storageRepository,
        partyRepository: partyRepository,
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Movements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suppliers & customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('party-name')), 'North Supply');
    await tester.enterText(
      find.byKey(const Key('party-email')),
      'orders@example.com',
    );
    await tester.tap(find.byKey(const Key('save-party')));
    await tester.pumpAndSettle();
    final supplier = (await partyRepository.getParties()).single;
    expect(supplier.type, StoragePartyType.supplier);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Receive'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('movement-party')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('North Supply').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('movement-to-location')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Warehouse / Zone / Aisle / Shelf / Garage shelf').last,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('movement-quantity')), '4');
    await tester.ensureVisible(find.byKey(const Key('save-movement')));
    await tester.tap(find.byKey(const Key('save-movement')));
    await tester.pumpAndSettle();

    final receipt = (await storageRepository.getMovements()).single;
    expect(receipt.partyId, supplier.id);
    expect(receipt.supplierCustomer, supplier.name);
  });

  testWidgets('user confirms a stock count as adjustment movements', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final repository = _MemoryStorageRepository();
    final item = StorageItem(name: 'Counted bolts', category: 'Tools');
    final foundItem = StorageItem(
      name: 'Found gloves',
      category: 'Clothing',
      barcode: 'FOUND-101',
    );
    await repository.addItem(
      item,
      openingStock: 5,
      locationId: repository.binId,
    );
    await repository.addItem(
      foundItem,
      openingStock: 0,
      locationId: repository.binId,
    );
    expect(
      (await repository.getItems())
          .singleWhere((storedItem) => storedItem.id == foundItem.id)
          .barcode,
      'FOUND-101',
    );
    await tester.pumpWidget(
      MyApp(
        storageRepository: repository,
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Counts'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('start-stock-count')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('confirm-start-stock-count')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const Key('scan-stock-count-item')));
    await tester.tap(find.byKey(const Key('scan-stock-count-item')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('manual-barcode-field')),
      'FOUND-101',
    );
    await tester.tap(find.byKey(const Key('manual-barcode-submit')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(Key('stock-count-bin-choice-${repository.binId}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No active item matches that barcode.'), findsNothing);
    expect(
      (await repository.getStockCountSessions()).single.lines.any(
        (line) => line.itemId == foundItem.id,
      ),
      isTrue,
    );

    final countField = find.byKey(
      Key('counted-quantity-${item.id}-${repository.binId}'),
    );
    expect(countField, findsOneWidget);
    await tester.enterText(countField, '3');
    final foundCountField = find.byKey(
      Key('counted-quantity-${foundItem.id}-${repository.binId}'),
    );
    await tester.ensureVisible(foundCountField);
    await tester.enterText(foundCountField, '1');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('complete-stock-count')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Confirm').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('Count history'), findsOneWidget);
    expect(
      repository.movements.where(
        (movement) =>
            movement.type == StockMovementType.adjustment &&
            movement.reason == 'count correction',
      ),
      hasLength(2),
    );
    expect(
      (await repository.getItems())
          .singleWhere((storedItem) => storedItem.id == item.id)
          .currentStock,
      3,
    );
    expect(
      (await repository.getItems())
          .singleWhere((storedItem) => storedItem.id == foundItem.id)
          .currentStock,
      1,
    );
    debugDefaultTargetPlatformOverride = null;
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses dark theme when the system requests dark mode', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(),
      ),
    );
    await tester.pumpAndSettle();

    final loginContext = tester.element(
      find.byKey(const Key('login-username')),
    );
    expect(Theme.of(loginContext).brightness, Brightness.dark);
  });

  testWidgets('login uses a side-by-side layout on wide screens', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wide-login-layout')), findsOneWidget);
    expect(find.byKey(const Key('demo-access-hint')), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('login-brand-panel'))).right,
      lessThan(tester.getRect(find.text('Welcome back')).left),
    );
  });

  testWidgets('wide storage uses a grid and supports pull to refresh', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _MemoryStorageRepository();
    for (var index = 0; index < 12; index++) {
      await repository.addItem(
        StorageItem(
          name: 'Stored item $index',
          category: 'Tools',
          location: 'Garage',
        ),
        openingStock: index + 1,
        locationId: repository.binId,
      );
    }
    await tester.pumpWidget(
      MyApp(
        storageRepository: repository,
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Storage'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('storage-grid')), findsOneWidget);
    expect(repository.getItemsCalls, 1);
    expect(
      tester
          .widget<AnimatedSlide>(find.byKey(const Key('add-fab-visibility')))
          .offset,
      Offset.zero,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AnimatedSlide>(find.byKey(const Key('add-fab-visibility')))
          .offset,
      const Offset(0, 2),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 700));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AnimatedSlide>(find.byKey(const Key('add-fab-visibility')))
          .offset,
      Offset.zero,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 320));
    await tester.pumpAndSettle();
    expect(repository.getItemsCalls, 2);
  });

  testWidgets('large text keeps the storage list readable without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(2)),
              child: StorageItemsPage(
                items: [
                  StorageItem(
                    name: 'Camping tent with a very long item name',
                    category: 'Tools',
                    location: 'Top shelf in the garage',
                    notes:
                        'A longer note that should wrap safely at large text '
                        'sizes without pushing the controls off screen.',
                    minStock: 3,
                  ).withCurrentStock(24),
                ],
                hasStoredItems: true,
                initialQuery: '',
                categoryFilter: 'All',
                sortOption: StorageSortOption.newest,
                role: UserRole.admin,
                onOpenActivity: () {},
                onQueryChanged: (_) {},
                onCategoryFilterChanged: (_) {},
                onSortChanged: (_) {},
                onRefresh: () async {},
                onAdd: () {},
                onLogout: () {},
                onOpenItem: (_) {},
                onEdit: (_) {},
                onDelete: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('storage-list')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text reflows overview summaries without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(2)),
              child: StorageOverviewPage(
                items: const [],
                role: UserRole.admin,
                onOpenActivity: () {},
                onAdd: () {},
                onLogout: () {},
                onOpenStorage: () {},
                onOpenItem: (_) {},
                onEdit: (_) {},
                onDelete: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('TOTAL UNITS'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('TOTAL UNITS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('viewer cannot access item creation or user management', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StorageItemsPage(
            items: const [],
            hasStoredItems: false,
            initialQuery: '',
            categoryFilter: 'All',
            sortOption: StorageSortOption.newest,
            onQueryChanged: (_) {},
            onCategoryFilterChanged: (_) {},
            onSortChanged: (_) {},
            onRefresh: () async {},
            role: UserRole.viewer,
            onLogout: () {},
            onOpenActivity: () {},
            onOpenItem: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Add item'), findsNothing);
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    expect(find.text('Manage users'), findsNothing);
    expect(find.text('Activity log'), findsOneWidget);
  });

  testWidgets('reports tab provides report selection and export actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('storage-reports-list')), findsOneWidget);
    expect(find.text('Export Excel'), findsOneWidget);
    expect(find.text('Export PDF'), findsOneWidget);
    expect(find.text('Current stock by item'), findsNWidgets(2));
  });

  testWidgets('location manager creates the warehouse hierarchy', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    await tester.pumpWidget(
      MyApp(
        storageRepository: repository,
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Locations'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-warehouse')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('location-name-field')),
      'North warehouse',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final warehouse = repository.locations.last;
    expect(warehouse.level, LocationLevel.warehouse);
    await tester.tap(find.byKey(Key('location-actions-${warehouse.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add zone'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('location-name-field')),
      'Cold storage',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.locations.last.level, LocationLevel.zone);
    await tester.tap(find.text('North warehouse'));
    await tester.pumpAndSettle();
    expect(find.text('Cold storage'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('location picker drills down from warehouse to bin', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    late Future<StorageLocation?> selection;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                selection = showLocationPicker(
                  context,
                  locations: repository.locations,
                );
              },
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();

    for (final entry in [
      ('warehouse', 'Warehouse'),
      ('zone', 'Zone'),
      ('aisle', 'Aisle'),
      ('shelf', 'Shelf'),
      ('bin', 'Garage shelf'),
    ]) {
      await tester.tap(find.byKey(Key('location-level-${entry.$1}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.$2).last);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const Key('location-picker-confirm')));
    await tester.pumpAndSettle();
    expect((await selection)?.id, repository.binId);
  });

  testWidgets('movement form rejects over-issuing and records valid issues', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    await repository.addItem(
      StorageItem(name: 'Tape', category: 'General'),
      openingStock: 5,
      locationId: repository.binId,
    );
    await tester.pumpWidget(
      MyApp(
        storageRepository: repository,
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Movements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Issue'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('movement-from-location')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Warehouse / Zone / Aisle / Shelf / Garage shelf').last,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Warehouse / Zone / Aisle / Shelf / Garage shelf'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('movement-quantity')), '6');
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-movement')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('save-movement')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Not enough stock in the selected source location'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('movement-quantity')), '3');
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-movement')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('save-movement')));
    await tester.pumpAndSettle();
    expect(find.text('Stock movements'), findsOneWidget);
    expect((await repository.getItems()).single.currentStock, 2);
    expect(
      (await repository.getMovements(type: StockMovementType.outStock)),
      hasLength(1),
    );
  });

  testWidgets('user can sign in, add, and edit a storage item', (
    WidgetTester tester,
  ) async {
    final sessionRepository = _MemorySessionRepository();
    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: sessionRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a username'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-username')), 'nour');
    await tester.enterText(find.byKey(const Key('login-password')), 'wrong');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('login-submit')))
          .onPressed,
      isNull,
    );
    await tester.pumpAndSettle();
    expect(find.text('That password is not correct.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-password')), '123');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing in storage yet'), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(find.text('Item name is required'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('storage-item-name')),
      'Camping tent',
    );
    await tester.enterText(find.byKey(const Key('storage-opening-stock')), '2');
    await tester.enterText(find.byKey(const Key('storage-min-stock')), '2');
    await tester.ensureVisible(
      find.byKey(const Key('choose-storage-location')),
    );
    await tester.tap(find.byKey(const Key('choose-storage-location')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('location-picker-search')),
      'garage shelf',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garage shelf').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('location-picker-confirm')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Storage'));
    await tester.pumpAndSettle();
    expect(find.text('Camping tent'), findsOneWidget);
    expect(find.textContaining('General  ·  '), findsOneWidget);
    expect(find.text('×2'), findsOneWidget);
    expect(find.text('Low stock'), findsOneWidget);
    expect(find.text('Nothing in storage yet'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Camping tent'));
    await tester.tap(find.text('Camping tent'));
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Hero &&
            widget.tag.toString().startsWith('storage-item-icon-'),
      ),
      findsOneWidget,
    );
    final addStockLocationButton = find.byKey(const Key('add-stock-location'));
    final detailsScrollable = find
        .ancestor(of: addStockLocationButton, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      addStockLocationButton,
      200,
      scrollable: detailsScrollable,
    );
    await tester.tap(find.byKey(const Key('add-stock-location')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('location-picker-search')),
      'bulk bin',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bulk bin').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('location-picker-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add stock').last);
    await tester.pumpAndSettle();
    expect(find.text('3 Piece'), findsWidgets);

    await tester.ensureVisible(find.text('Stock by location'));
    final increaseStockButton = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton &&
          widget.tooltip?.startsWith('Increase stock at') == true &&
          widget.tooltip?.contains('Garage shelf') == true,
    );
    await tester.ensureVisible(increaseStockButton);
    expect(tester.widget<IconButton>(increaseStockButton).onPressed, isNotNull);
    await tester.tap(increaseStockButton);
    await tester.pumpAndSettle();
    expect(find.text('4 Piece'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Storage'));
    await tester.pumpAndSettle();
    expect(find.text('Inside your storage'), findsOneWidget);
    expect(find.byKey(const Key('storage-list')), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Tools'));
    await tester.tap(find.widgetWithText(FilterChip, 'Tools'));
    await tester.pumpAndSettle();
    expect(find.text('No matching items'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'All'));
    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('storage-search')), 'tent');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Camping tent'), findsOneWidget);
    await tester.tap(find.byKey(const Key('clear-storage-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('storage-search')), 'desk');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('No matching items'), findsOneWidget);
    await tester.tap(find.byKey(const Key('clear-storage-search')));
    await tester.pumpAndSettle();
    expect(find.text('Camping tent'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Sort items'));
    await tester.tap(find.byTooltip('Sort items'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name A–Z'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Camping tent'));
    await tester.pumpAndSettle();

    expect(find.text('Edit item'), findsOneWidget);
    expect(find.byKey(const Key('storage-opening-stock')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('storage-item-notes')),
      'Updated note',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('×4'), findsOneWidget);
    expect(find.text('Updated note'), findsOneWidget);
    expect(find.textContaining('General  ·  '), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(Dismissible).first);
    await tester.drag(find.byType(Dismissible).first, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete Camping tent?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Camping tent'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Camping tent'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Account menu'));
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(sessionRepository.username, isNull);
  });

  testWidgets('saved session skips the login page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(username: 'nour'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Nothing in storage yet'), findsOneWidget);
  });

  testWidgets('settings persist theme and switch the app to Arabic RTL', (
    WidgetTester tester,
  ) async {
    final settingsRepository = InMemorySettingsRepository();
    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(username: 'nour'),
        settingsRepository: settingsRepository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-list')), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arabic').last);
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('ar'));
    expect(
      Directionality.of(tester.element(find.byKey(const Key('settings-list')))),
      TextDirection.rtl,
    );
    expect(find.text('الإعدادات'), findsWidgets);
    final saved = await settingsRepository.load();
    expect(saved.themeMode, ThemeMode.dark);
    expect(saved.language, AppLanguage.arabic);
  });

  testWidgets('new item form uses configured unit and low-stock defaults', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (sheetContext) => AddStorageItemSheet(
                  locations: repository.locations,
                  defaultUnit: UnitOfMeasure.carton,
                  defaultMinStock: 7,
                ),
              ),
              child: const Text('Open form'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('storage-min-stock')))
          .controller!
          .text,
      '7',
    );
    expect(find.text('Carton'), findsWidgets);
  });

  testWidgets(
    'navigation uses a rail on wide screens and a bottom bar on phones',
    (WidgetTester tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1200, 900);
      await tester.pumpWidget(
        MyApp(
          storageRepository: _MemoryStorageRepository(),
          sessionRepository: _MemorySessionRepository(username: 'nour'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        MyApp(
          storageRepository: _MemoryStorageRepository(),
          sessionRepository: _MemorySessionRepository(username: 'nour'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    },
  );

  testWidgets('Arabic locale renders workspace tabs in RTL without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        storageRepository: _MemoryStorageRepository(),
        sessionRepository: _MemorySessionRepository(username: 'nour'),
        settingsRepository: InMemorySettingsRepository(
          const AppSettings(language: AppLanguage.arabic),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.text('نظرة عامة'))),
      TextDirection.rtl,
    );
    for (final label in [
      'المخزون',
      'المواقع',
      'الحركات',
      'الجرد',
      'التقارير',
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      final error = tester.takeException();
      if (error != null) {
        fail('Layout error after tapping $label: $error');
      }
    }
    expect(find.text('التقارير'), findsWidgets);

    await tester.tap(find.text('نظرة عامة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('قائمة الحساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-list')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expiry page honors the configured warning window', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryStorageRepository();
    final today = DateTime.now();
    final item = StorageItem(
      id: 'food',
      sku: 'FOOD-1',
      name: 'Canned food',
      category: 'General',
      location: 'Garage shelf',
    );
    final location = repository.locations.last;
    final batch = StockBatchBalance(
      itemId: item.id,
      locationId: location.id,
      batchNumber: 'SOON',
      expiryDate: DateTime(today.year, today.month, today.day + 10),
      receivedAt: today,
      quantity: 2,
    );

    Future<void> pumpExpiryPage(int days) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ExpiryTrackingPage(
            batches: [batch],
            items: [item],
            locations: repository.locations,
            expiringSoonDays: days,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpExpiryPage(30);
    expect(find.text('Expiring soon (1)'), findsOneWidget);
    await pumpExpiryPage(5);
    expect(find.text('Expiring soon (0)'), findsOneWidget);
  });
}

class _MemoryStorageRepository implements StorageRepository {
  final List<StorageItem> _items = [];
  final List<StockMovement> _movements = [];
  final List<StockCountSession> _stockCountSessions = [];
  final List<StorageLocation> _locations = [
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
      name: 'Garage shelf',
      level: LocationLevel.bin,
      parentId: 'shelf',
    ),
    StorageLocation(
      id: 'bin-2',
      name: 'Bulk bin',
      level: LocationLevel.bin,
      parentId: 'shelf',
    ),
  ];
  int getItemsCalls = 0;
  String get binId => 'bin';
  List<StorageLocation> get locations => List.unmodifiable(_locations);
  List<StockMovement> get movements => List.unmodifiable(_movements);

  @override
  Future<List<StorageItem>> getItems() async {
    getItemsCalls++;
    final paths = {
      for (final location in _locations)
        location.id: locationPath(location, _locations),
    };
    return _items.where((item) => item.isActive).map((item) {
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
    return _movements.where((movement) {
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
    return _locations
        .where((location) => includeArchived || location.isActive)
        .toList();
  }

  @override
  Future<List<StockBatchBalance>> getBatchBalances({
    String? itemId,
    String? locationId,
  }) async => deriveStockBatchBalances(_movements)
      .where(
        (batch) =>
            (itemId == null || batch.itemId == itemId) &&
            (locationId == null || batch.locationId == locationId),
      )
      .toList();

  @override
  Future<List<StockCountSession>> getStockCountSessions() async =>
      List.of(_stockCountSessions);

  @override
  Future<StockCountSession> beginStockCount({
    String? locationId,
    required String createdBy,
  }) async {
    final lines = <StockCountLine>[];
    for (final item in _items.where((item) => item.isActive)) {
      for (final entry in _stockByLocation(item.id).entries) {
        final location = _locations.singleWhere(
          (value) => value.id == entry.key,
        );
        if (entry.value > 0 &&
            _isInsideCountScope(location, locationId, _locations)) {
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
    _stockCountSessions.add(session);
    return session;
  }

  @override
  Future<StockCountSession> addStockCountLine(
    String sessionId,
    String itemId,
    String locationId,
  ) async {
    final index = _stockCountSessions.indexWhere(
      (session) => session.id == sessionId,
    );
    final session = _stockCountSessions[index];
    final updated = session.copyWith(
      lines: [
        ...session.lines,
        StockCountLine(
          itemId: itemId,
          locationId: locationId,
          systemQuantity: _stockByLocation(itemId)[locationId] ?? 0,
        ),
      ],
    );
    _stockCountSessions[index] = updated;
    return updated;
  }

  @override
  Future<void> saveStockCountSession(StockCountSession session) async {
    final index = _stockCountSessions.indexWhere(
      (stored) => stored.id == session.id,
    );
    _stockCountSessions[index] = session;
  }

  @override
  Future<StockCountSession> completeStockCount(
    String sessionId, {
    required String createdBy,
  }) async {
    final index = _stockCountSessions.indexWhere(
      (session) => session.id == sessionId,
    );
    final session = _stockCountSessions[index];
    for (var lineIndex = 0; lineIndex < session.lines.length; lineIndex++) {
      final line = session.lines[lineIndex];
      final difference = line.countedQuantity! - line.systemQuantity;
      if (difference == 0) continue;
      final item = _items.singleWhere((value) => value.id == line.itemId);
      _movements.add(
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
    _stockCountSessions[index] = completed;
    return completed;
  }

  @override
  Future<void> addItem(
    StorageItem item, {
    required int openingStock,
    required String locationId,
    String createdBy = 'Local user',
  }) async {
    _items.insert(0, item.copyWith(defaultLocationId: locationId));
    if (openingStock > 0) {
      _movements.add(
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
    final index = _items.indexWhere((storedItem) => storedItem.id == item.id);
    if (index == -1) {
      throw StateError('Cannot update a storage item that does not exist.');
    }
    _items[index] = item.copyWith(
      defaultLocationId:
          item.defaultLocationId ?? _items[index].defaultLocationId,
    );
  }

  @override
  Future<StorageItem> changeStock(
    String itemId,
    String locationId,
    int delta, {
    String createdBy = 'Local user',
  }) async {
    final item = _items.singleWhere((storedItem) => storedItem.id == itemId);
    final currentStock = _stockByLocation(itemId)[locationId] ?? 0;
    if (currentStock + delta < 0) {
      throw const InsufficientStockException('Stock cannot go below zero.');
    }
    _movements.add(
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
    final item = _items.singleWhere(
      (storedItem) => storedItem.id == movement.itemId,
    );
    final fromLocationId = movement.fromLocationId;
    if (fromLocationId != null &&
        (_stockByLocation(item.id)[fromLocationId] ?? 0) < movement.quantity) {
      throw const InsufficientStockException(
        'Not enough stock in the selected source location.',
      );
    }
    _movements.add(movement);
  }

  @override
  Future<void> addLocation(StorageLocation location) async {
    _locations.add(location);
  }

  @override
  Future<void> updateLocation(StorageLocation location) async {
    final index = _locations.indexWhere(
      (storedLocation) => storedLocation.id == location.id,
    );
    if (index < 0) throw StateError('Storage location does not exist.');
    _locations[index] = location;
  }

  @override
  Future<void> archiveLocation(String id) async {
    if (_locations.any(
      (location) => location.parentId == id && location.isActive,
    )) {
      throw LocationHasActiveChildrenException();
    }
    if (_movements.fold(
          0,
          (quantity, movement) => quantity + movement.quantityAt(id),
        ) >
        0) {
      throw const LocationHasStockException('Location still contains stock.');
    }
    await _setLocationActive(id, false);
  }

  @override
  Future<void> restoreLocation(String id) async {
    await _setLocationActive(id, true);
  }

  Future<void> _setLocationActive(String id, bool isActive) async {
    final index = _locations.indexWhere((location) => location.id == id);
    if (index < 0) throw StateError('Storage location does not exist.');
    _locations[index] = _locations[index].copyWith(isActive: isActive);
  }

  Map<String, int> _stockByLocation(String itemId) {
    final totals = <String, int>{};
    for (final movement in _movements.where(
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

class _MemorySessionRepository implements SessionRepository {
  _MemorySessionRepository({this.username});

  String? username;
  UserRole role = UserRole.admin;

  @override
  Future<AppUser?> getCurrentUser() async =>
      username == null ? null : AppUser(username: username!, role: role);

  @override
  Future<void> saveCurrentUser(AppUser user) async {
    username = user.username;
    role = user.role;
  }

  @override
  Future<void> clearSession() async {
    username = null;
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
