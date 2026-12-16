import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show HapticFeedback, PlatformException;

import '../../../auth/data/session_repository.dart';
import '../../../auth/data/user_role_repository.dart';
import '../../../auth/models/app_user.dart';
import '../../../auth/state/session_controller.dart';
import '../../../auth/user_management_page.dart';
import '../../data/party_repository.dart';
import '../../data/storage_repository.dart';
import '../../data/activity_log_repository.dart';
import '../../models/storage_party.dart';
import '../../models/activity_log_entry.dart';
import '../../models/stock_count_session.dart';
import '../../models/stock_movement.dart';
import '../../models/storage_item.dart';
import '../../models/storage_location.dart';
import '../../state/storage_controller.dart';
import '../../state/party_controller.dart';
import '../../services/local_alert_service.dart';
import '../../../settings/models/app_settings.dart';
import '../../../settings/state/settings_controller.dart';
import '../../../settings/ui/settings_page.dart';
import '../../../../l10n/l10n.dart';
import '../widgets/add_storage_item_sheet.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/stock_quantity_dialog.dart';
import 'storage_locations_page.dart';
import 'storage_item_details_page.dart';
import 'stock_movement_form_page.dart';
import 'storage_movements_page.dart';
import 'storage_items_page.dart';
import 'storage_overview_page.dart';
import 'barcode_scanner_page.dart';
import 'expiry_tracking_page.dart';
import 'party_management_page.dart';
import 'activity_log_page.dart';
import 'storage_counts_page.dart';
import 'stock_count_session_page.dart';
import 'storage_reports_page.dart';

class StorageHomePage extends ConsumerStatefulWidget {
  const StorageHomePage({super.key});

  @override
  ConsumerState<StorageHomePage> createState() => _StorageHomePageState();
}

class _StorageHomePageState extends ConsumerState<StorageHomePage> {
  bool _showAddButton = true;

  bool _handleScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is! ScrollUpdateNotification) return false;

    final delta = notification.scrollDelta;
    if (delta == null || delta == 0) return false;

    final shouldShow = notification.metrics.pixels <= 0 || delta < 0;
    if (shouldShow != _showAddButton) {
      setState(() => _showAddButton = shouldShow);
    }
    return false;
  }

  void _selectTab(int index) {
    if (!_showAddButton) setState(() => _showAddButton = true);
    ref.read(storageControllerProvider.notifier).selectTab(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ref = this.ref;
    final user =
        ref.watch(sessionControllerProvider).asData?.value ??
        const AppUser(username: 'Local user', role: UserRole.viewer);
    final role = user.role;
    final appSettings =
        ref.watch(settingsControllerProvider).asData?.value ??
        AppSettings.defaults;
    ref.listen(storageControllerProvider, (previous, next) {
      final currentState = next.asData?.value;
      if (currentState != null) {
        unawaited(_syncDashboardAlerts(context, ref, currentState));
      }
    });
    final storageState = ref.watch(storageControllerProvider);
    return storageState.when(
      data: (state) {
        final pageBody = NotificationListener<ScrollNotification>(
          onNotification: _handleScroll,
          child: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.025),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.center,
                children: [
                  for (final child in previousChildren)
                    HeroMode(enabled: false, child: child),
                  ?currentChild,
                ],
              ),
              child: switch (state.selectedTabIndex) {
                0 => StorageOverviewPage(
                  key: const ValueKey('overview-tab'),
                  items: state.items,
                  movements: state.movements,
                  batchBalances: state.batchBalances,
                  expiryWarningDays: appSettings.expiryWarningDays,
                  role: role,
                  onAdd: role.canManageInventory
                      ? () => unawaited(_openItemForm(context, ref))
                      : null,
                  onLogout: () => unawaited(_logOut(context, ref)),
                  onOpenActivity: () => _openActivityLog(context, ref),
                  onOpenSettings: () => _openSettings(context),
                  onManageUsers: role.canManageUsers
                      ? () => _openUserManagement(context, ref)
                      : null,
                  onOpenStorage: () {
                    ref.read(storageControllerProvider.notifier).selectTab(1);
                  },
                  onOpenItem: (item) => _openDetails(context, ref, item),
                  onEdit: role.canManageInventory
                      ? (item) => unawaited(
                          _openItemForm(context, ref, existingItem: item),
                        )
                      : null,
                  onDelete: role.canManageInventory
                      ? (item) => unawaited(_deleteItem(context, ref, item))
                      : null,
                  onReceiveStock: role.canRecordMovements
                      ? (item) => unawaited(
                          _openMovementForm(
                            context,
                            ref,
                            type: StockMovementType.inStock,
                            itemId: item.id,
                          ),
                        )
                      : null,
                  onOpenExpiry: () => _openExpiryTracking(context, ref),
                ),
                1 => StorageItemsPage(
                  key: const ValueKey('storage-tab'),
                  items: state.filteredItems,
                  hasStoredItems: state.items.isNotEmpty,
                  role: role,
                  initialQuery: state.query,
                  categoryFilter: state.categoryFilter,
                  sortOption: state.sortOption,
                  onQueryChanged: (query) {
                    ref
                        .read(storageControllerProvider.notifier)
                        .setQuery(query);
                  },
                  onCategoryFilterChanged: (category) {
                    ref
                        .read(storageControllerProvider.notifier)
                        .setCategoryFilter(category);
                  },
                  onSortChanged: (sortOption) {
                    ref
                        .read(storageControllerProvider.notifier)
                        .setSortOption(sortOption);
                  },
                  onRefresh: () async {
                    try {
                      await ref
                          .read(storageControllerProvider.notifier)
                          .refreshItems();
                    } on StoragePersistenceException catch (error) {
                      if (context.mounted) _showMessage(context, error.message);
                    }
                  },
                  onAdd: role.canManageInventory
                      ? () => unawaited(_openItemForm(context, ref))
                      : null,
                  onLogout: () => unawaited(_logOut(context, ref)),
                  onOpenActivity: () => _openActivityLog(context, ref),
                  onOpenSettings: () => _openSettings(context),
                  onManageUsers: role.canManageUsers
                      ? () => _openUserManagement(context, ref)
                      : null,
                  onOpenItem: (item) => _openDetails(context, ref, item),
                  onEdit: role.canManageInventory
                      ? (item) => unawaited(
                          _openItemForm(context, ref, existingItem: item),
                        )
                      : null,
                  onDelete: role.canManageInventory
                      ? (item) => unawaited(_deleteItem(context, ref, item))
                      : null,
                ),
                2 => StorageLocationsPage(
                  key: const ValueKey('locations-tab'),
                  locations: state.locations,
                  canManageLocations: role.canManageLocations,
                  onAdd: (location) => _addLocation(context, ref, location),
                  onUpdate: (location) =>
                      _updateLocation(context, ref, location),
                  onArchive: (id) => _archiveLocation(context, ref, id),
                  onRestore: (id) => _restoreLocation(context, ref, id),
                ),
                3 => StorageMovementsPage(
                  key: const ValueKey('movements-tab'),
                  items: state.items,
                  movements: state.movements,
                  locations: state.locations,
                  canRecordMovements: role.canRecordMovements,
                  canScanItems: role.canScanItems,
                  canManageContacts: role.canManageContacts,
                  onAddMovement: (type) =>
                      unawaited(_openMovementForm(context, ref, type: type)),
                  onRefresh: () => _refreshMovements(context, ref),
                  onOpenItem: (item) => _openDetails(context, ref, item),
                  onScanBarcode: () =>
                      unawaited(_scanAndLookupBarcode(context, ref)),
                  onManageParties: () =>
                      unawaited(_openPartyManagement(context, ref)),
                  onOpenExpiry: () => _openExpiryTracking(context, ref),
                ),
                4 => StorageCountsPage(
                  key: const ValueKey('counts-tab'),
                  sessions: state.stockCountSessions,
                  locations: state.locations,
                  canManageCounts: role.canManageCounts,
                  onStart: (locationId) => ref
                      .read(storageControllerProvider.notifier)
                      .beginStockCount(
                        locationId: locationId,
                        createdBy:
                            ref
                                .read(sessionControllerProvider)
                                .asData
                                ?.value
                                ?.username ??
                            'Local user',
                      ),
                  onOpen: (session) => _openStockCount(context, ref, session),
                ),
                5 => StorageReportsPage(
                  key: const ValueKey('reports-tab'),
                  items: state.items,
                  movements: state.movements,
                  locations: state.locations,
                  batchBalances: state.batchBalances,
                ),
                _ => StorageMovementsPage(
                  key: const ValueKey('movements-tab'),
                  items: state.items,
                  movements: state.movements,
                  locations: state.locations,
                  canRecordMovements: role.canRecordMovements,
                  canScanItems: role.canScanItems,
                  canManageContacts: role.canManageContacts,
                  onAddMovement: (type) =>
                      unawaited(_openMovementForm(context, ref, type: type)),
                  onRefresh: () => _refreshMovements(context, ref),
                  onOpenItem: (item) => _openDetails(context, ref, item),
                  onScanBarcode: () =>
                      unawaited(_scanAndLookupBarcode(context, ref)),
                  onManageParties: () =>
                      unawaited(_openPartyManagement(context, ref)),
                  onOpenExpiry: () => _openExpiryTracking(context, ref),
                ),
              },
            ),
          ),
        );
        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 900;
            final navItems = _navigationItems(l10n);
            return Scaffold(
              body: useRail
                  ? Row(
                      children: [
                        SafeArea(
                          child: NavigationRail(
                            selectedIndex: state.selectedTabIndex,
                            onDestinationSelected: _selectTab,
                            labelType: NavigationRailLabelType.all,
                            destinations: [
                              for (final item in navItems)
                                NavigationRailDestination(
                                  icon: Icon(item.icon),
                                  selectedIcon: Icon(item.selectedIcon),
                                  label: Text(item.label),
                                ),
                            ],
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: pageBody),
                      ],
                    )
                  : pageBody,
              bottomNavigationBar: useRail
                  ? null
                  : NavigationBar(
                      selectedIndex: state.selectedTabIndex,
                      onDestinationSelected: _selectTab,
                      destinations: [
                        for (final item in navItems)
                          NavigationDestination(
                            icon: Icon(item.icon),
                            selectedIcon: Icon(item.selectedIcon),
                            label: item.label,
                          ),
                      ],
                    ),
              floatingActionButton:
                  state.selectedTabIndex >= 2 || !role.canManageInventory
                  ? null
                  : AnimatedSlide(
                      key: const Key('add-fab-visibility'),
                      offset: _showAddButton ? Offset.zero : const Offset(0, 2),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: AnimatedOpacity(
                        opacity: _showAddButton ? 1 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: ExcludeSemantics(
                          excluding: !_showAddButton,
                          child: IgnorePointer(
                            ignoring: !_showAddButton,
                            child: FloatingActionButton.extended(
                              onPressed: () =>
                                  unawaited(_openItemForm(context, ref)),
                              icon: const Icon(Icons.add),
                              label: Text(l10n.addItemTooltip),
                            ),
                          ),
                        ),
                      ),
                    ),
            );
          },
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => _StorageLoadError(
        error: error,
        onRetry: () => ref.invalidate(storageControllerProvider),
      ),
    );
  }
}

List<_HomeNavItem> _navigationItems(AppLocalizations l10n) => [
  _HomeNavItem(
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    label: l10n.navOverview,
  ),
  _HomeNavItem(
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2,
    label: l10n.navStorage,
  ),
  _HomeNavItem(
    icon: Icons.warehouse_outlined,
    selectedIcon: Icons.warehouse,
    label: l10n.navLocations,
  ),
  _HomeNavItem(
    icon: Icons.swap_horiz,
    selectedIcon: Icons.swap_horiz,
    label: l10n.navMovements,
  ),
  _HomeNavItem(
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
    label: l10n.navCounts,
  ),
  _HomeNavItem(
    icon: Icons.assessment_outlined,
    selectedIcon: Icons.assessment,
    label: l10n.navReports,
  ),
];

class _HomeNavItem {
  const _HomeNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

Future<void> _syncDashboardAlerts(
  BuildContext context,
  WidgetRef ref,
  StorageState state,
) async {
  try {
    final expiryWarningDays =
        ref.read(settingsControllerProvider).asData?.value.expiryWarningDays ??
        AppSettings.defaults.expiryWarningDays;
    await ref
        .read(localAlertServiceProvider)
        .syncDashboardAlerts(
          items: state.items,
          batches: state.batchBalances,
          expiringSoonDays: expiryWarningDays,
        );
  } on PlatformException catch (error) {
    if (context.mounted) {
      _showMessage(context, error.message ?? context.l10n.alertErrorFallback);
    }
  }
}

void _openStockCount(
  BuildContext context,
  WidgetRef ref,
  StockCountSession session,
) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (context) => StockCountSessionPage(
        session: session,
        items: ref.read(storageControllerProvider).requireValue.items,
        locations: ref.read(storageControllerProvider).requireValue.locations,
        onScanBarcode: () => scanOrEnterBarcode(context),
        readOnly: !ref
            .read(sessionControllerProvider)
            .asData!
            .value!
            .role
            .canManageCounts,
        onAddLine: (sessionId, itemId, locationId) => ref
            .read(storageControllerProvider.notifier)
            .addStockCountLine(sessionId, itemId, locationId),
        onSave: (updatedSession) => ref
            .read(storageControllerProvider.notifier)
            .saveStockCountSession(updatedSession),
        onComplete: (sessionId) => ref
            .read(storageControllerProvider.notifier)
            .completeStockCount(
              sessionId,
              createdBy:
                  ref.read(sessionControllerProvider).asData?.value?.username ??
                  'Local user',
            ),
      ),
    ),
  );
}

Future<void> _openItemForm(
  BuildContext context,
  WidgetRef ref, {
  StorageItem? existingItem,
  String? initialBarcode,
}) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageInventory ??
      false)) {
    _showMessage(context, context.l10n.roleCannotEditInventory);
    return;
  }
  final settings =
      ref.read(settingsControllerProvider).asData?.value ??
      AppSettings.defaults;
  final result = await showModalBottomSheet<StorageItemFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => AddStorageItemSheet(
      initialItem: existingItem,
      initialBarcode: initialBarcode,
      defaultUnit: settings.defaultUnit,
      defaultMinStock: settings.lowStockThreshold,
      onScanBarcode: () => scanOrEnterBarcode(context),
      locations: ref.read(storageControllerProvider).requireValue.locations,
    ),
  );

  if (result == null || !context.mounted) return;
  final item = result.item;

  try {
    final controller = ref.read(storageControllerProvider.notifier);
    if (existingItem == null) {
      await controller.addItem(
        item,
        openingStock: result.openingStock ?? 0,
        locationId: result.locationId,
      );
    } else {
      await controller.updateItem(item);
    }
  } on DuplicateSkuException catch (error) {
    if (!context.mounted) return;
    _showMessage(context, error.message);
    return;
  } on DuplicateBarcodeException catch (error) {
    if (!context.mounted) return;
    _showMessage(context, error.message);
    return;
  } on StoragePersistenceException catch (error) {
    if (!context.mounted) return;
    _showMessage(context, error.message);
    return;
  }

  if (!context.mounted) return;
  if (existingItem == null) unawaited(HapticFeedback.mediumImpact());
  _showMessage(
    context,
    existingItem == null
        ? context.l10n.itemAddedToStorage(item.name)
        : context.l10n.itemUpdated(item.name),
  );
}

Future<void> _scanAndLookupBarcode(BuildContext context, WidgetRef ref) async {
  final code = await scanOrEnterBarcode(context);
  if (code == null || !context.mounted) return;

  final normalizedCode = code.trim().toUpperCase();
  final items = ref.read(storageControllerProvider).requireValue.items;
  final matches = items
      .where(
        (item) =>
            item.barcode?.toUpperCase() == normalizedCode ||
            item.sku.toUpperCase() == normalizedCode,
      )
      .toList();

  if (matches.length > 1) {
    _showMessage(context, context.l10n.barcodeMultipleMatches);
    return;
  }
  if (matches.isEmpty) {
    final createItem = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.unknownBarcode),
        content: Text(context.l10n.unknownBarcodePrompt(code)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const Key('create-item-from-barcode'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.createItem),
          ),
        ],
      ),
    );
    if (createItem == true && context.mounted) {
      await _openItemForm(context, ref, initialBarcode: code);
    }
    return;
  }

  final item = matches.single;
  final action = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(item.name),
      content: Text(context.l10n.barcodeFoundPrompt(item.sku)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, 'view'),
          child: Text(context.l10n.viewItem),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, 'in'),
          child: Text(context.l10n.receive),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, 'out'),
          child: Text(context.l10n.issue),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  switch (action) {
    case 'view':
      _openDetails(context, ref, item);
    case 'in':
      unawaited(
        _openMovementForm(
          context,
          ref,
          type: StockMovementType.inStock,
          itemId: item.id,
        ),
      );
    case 'out':
      unawaited(
        _openMovementForm(
          context,
          ref,
          type: StockMovementType.outStock,
          itemId: item.id,
        ),
      );
  }
}

void _openDetails(BuildContext context, WidgetRef ref, StorageItem item) {
  final role = ref.read(sessionControllerProvider).asData?.value?.role;
  final canManageInventory = role?.canManageInventory ?? false;
  final canRecordMovements = role?.canRecordMovements ?? false;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => StorageItemDetailsPage(
        itemId: item.id,
        onEdit: canManageInventory
            ? (currentItem) => unawaited(
                _openItemForm(context, ref, existingItem: currentItem),
              )
            : null,
        onQuantityChanged: canRecordMovements
            ? (currentItem, locationId, delta) =>
                  _changeQuantity(context, ref, currentItem, locationId, delta)
            : null,
        onAddStock: canRecordMovements
            ? (currentItem) => _addStockToLocation(context, ref, currentItem)
            : null,
        onRecordMovement: canRecordMovements
            ? (currentItem, type) => unawaited(
                _openMovementForm(
                  context,
                  ref,
                  type: type,
                  itemId: currentItem.id,
                ),
              )
            : null,
      ),
    ),
  );
}

Future<void> _openMovementForm(
  BuildContext context,
  WidgetRef ref, {
  required StockMovementType type,
  String? itemId,
}) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canRecordMovements ??
      false)) {
    _showMessage(context, context.l10n.roleCannotRecordMovements);
    return;
  }
  final List<StorageParty> parties;
  try {
    parties = await ref.read(partyControllerProvider.future);
  } on PartyPersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
    return;
  }
  if (!context.mounted) return;
  final state = ref.read(storageControllerProvider).requireValue;
  final username = ref.read(sessionControllerProvider).asData?.value?.username;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) => StockMovementFormPage(
        items: state.items,
        locations: state.locations,
        parties: parties,
        batchBalances: state.batchBalances,
        initialType: type,
        initialItemId: itemId,
        createdBy: username ?? 'Local user',
        onSave: (movement) async {
          await ref
              .read(storageControllerProvider.notifier)
              .recordMovement(movement);
          if (context.mounted) {
            _showMessage(context, context.l10n.movementRecorded);
          }
        },
      ),
    ),
  );
}

Future<void> _openPartyManagement(BuildContext context, WidgetRef ref) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageContacts ??
      false)) {
    _showMessage(context, context.l10n.roleCannotManageContacts);
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (context) => const PartyManagementPage()),
  );
}

void _openActivityLog(BuildContext context, WidgetRef ref) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (context) =>
          ActivityLogPage(repository: ref.read(activityLogRepositoryProvider)),
    ),
  );
}

Future<void> _openUserManagement(BuildContext context, WidgetRef ref) async {
  final user = ref.read(sessionControllerProvider).asData?.value;
  if (user?.role.canManageUsers != true) {
    _showMessage(context, context.l10n.onlyAdminCanManageRoles);
    return;
  }
  final repository = ref.read(userRoleRepositoryProvider);
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (context) => UserManagementPage(
        repository: repository,
        currentUsername: user!.username,
        onRoleChanged: (username, role) async {
          final currentUser = ref.read(sessionControllerProvider).asData?.value;
          if (currentUser?.role.canManageUsers != true) {
            throw StateError('Only an admin can manage user roles.');
          }
          await repository.setRole(username, role);
          await ref
              .read(activityLogRepositoryProvider)
              .record(
                ActivityLogEntry(
                  actor: currentUser!.username,
                  action: 'Changed user role',
                  entityType: 'User',
                  entityId: username.toLowerCase(),
                  summary: 'Set $username role to ${role.label}.',
                ),
              );
        },
      ),
    ),
  );
}

void _openExpiryTracking(BuildContext context, WidgetRef ref) {
  final state = ref.read(storageControllerProvider).requireValue;
  final settings =
      ref.read(settingsControllerProvider).asData?.value ??
      AppSettings.defaults;
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (context) => ExpiryTrackingPage(
        batches: state.batchBalances,
        items: state.items,
        locations: state.locations,
        expiringSoonDays: settings.expiryWarningDays,
      ),
    ),
  );
}

void _openSettings(BuildContext context) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (context) => const SettingsPage()),
  );
}

Future<void> _refreshMovements(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(storageControllerProvider.notifier).refreshItems();
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  }
}

Future<void> _addStockToLocation(
  BuildContext context,
  WidgetRef ref,
  StorageItem item,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canRecordMovements ??
      false)) {
    _showMessage(context, context.l10n.roleCannotChangeStock);
    return;
  }
  final locations = ref.read(storageControllerProvider).requireValue.locations;
  final selectedLocation = await showLocationPicker(
    context,
    locations: locations,
  );
  if (selectedLocation == null || !context.mounted) return;

  final quantity = await showStockQuantityDialog(
    context,
    locationPath: locationPath(selectedLocation, locations),
  );
  if (quantity == null || !context.mounted) return;

  try {
    await ref
        .read(storageControllerProvider.notifier)
        .adjustStock(
          item.id,
          selectedLocation.id,
          quantity,
          createdBy:
              ref.read(sessionControllerProvider).asData?.value?.username ??
              'Local user',
        );
    unawaited(HapticFeedback.mediumImpact());
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  }
}

Future<void> _changeQuantity(
  BuildContext context,
  WidgetRef ref,
  StorageItem item,
  String locationId,
  int delta,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canRecordMovements ??
      false)) {
    _showMessage(context, context.l10n.roleCannotChangeStock);
    return;
  }
  try {
    if (delta == 0) return;
    await ref
        .read(storageControllerProvider.notifier)
        .adjustStock(
          item.id,
          locationId,
          delta,
          createdBy:
              ref.read(sessionControllerProvider).asData?.value?.username ??
              'Local user',
        );
    unawaited(HapticFeedback.selectionClick());
  } on InsufficientStockException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  }
}

Future<void> _addLocation(
  BuildContext context,
  WidgetRef ref,
  StorageLocation location,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageLocations ??
      false)) {
    _showMessage(context, context.l10n.roleCannotManageLocations);
    return;
  }
  try {
    await ref.read(storageControllerProvider.notifier).addLocation(location);
  } on DuplicateLocationNameException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on ArgumentError catch (error) {
    if (context.mounted) {
      _showMessage(
        context,
        error.message?.toString() ?? context.l10n.invalidLocation,
      );
    }
  }
}

Future<void> _updateLocation(
  BuildContext context,
  WidgetRef ref,
  StorageLocation location,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageLocations ??
      false)) {
    _showMessage(context, context.l10n.roleCannotManageLocations);
    return;
  }
  try {
    await ref.read(storageControllerProvider.notifier).updateLocation(location);
  } on DuplicateLocationNameException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on ArgumentError catch (error) {
    if (context.mounted) {
      _showMessage(
        context,
        error.message?.toString() ?? context.l10n.invalidLocation,
      );
    }
  }
}

Future<void> _archiveLocation(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageLocations ??
      false)) {
    _showMessage(context, context.l10n.roleCannotManageLocations);
    return;
  }
  try {
    await ref.read(storageControllerProvider.notifier).archiveLocation(id);
  } on LocationHasActiveChildrenException catch (error) {
    if (context.mounted) _showMessage(context, error.toString());
  } on LocationHasStockException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  }
}

Future<void> _restoreLocation(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageLocations ??
      false)) {
    _showMessage(context, context.l10n.roleCannotManageLocations);
    return;
  }
  try {
    await ref.read(storageControllerProvider.notifier).restoreLocation(id);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  } on StateError catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  }
}

Future<void> _deleteItem(
  BuildContext context,
  WidgetRef ref,
  StorageItem item,
) async {
  if (!(ref
          .read(sessionControllerProvider)
          .asData
          ?.value
          ?.role
          .canManageInventory ??
      false)) {
    _showMessage(context, context.l10n.roleCannotArchiveItems);
    return;
  }
  late final StorageItem deletedItem;
  try {
    deletedItem = await ref
        .read(storageControllerProvider.notifier)
        .archiveItem(item.id);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
    return;
  }

  unawaited(HapticFeedback.mediumImpact());
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.l10n.itemDeleted(deletedItem.name)),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () => unawaited(_restoreItem(context, ref, deletedItem)),
        ),
      ),
    );
}

Future<void> _restoreItem(
  BuildContext context,
  WidgetRef ref,
  StorageItem item,
) async {
  try {
    await ref.read(storageControllerProvider.notifier).restoreItem(item);
  } on StoragePersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
    return;
  }

  if (context.mounted) {
    _showMessage(context, context.l10n.itemRestored(item.name));
  }
}

Future<void> _logOut(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(sessionControllerProvider.notifier).signOut();
  } on SessionPersistenceException catch (error) {
    if (context.mounted) _showMessage(context, error.message);
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class _StorageLoadError extends StatelessWidget {
  const _StorageLoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 44,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(context.l10n.storageLoadError, style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                context.l10n.storageLoadErrorBody,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
