// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Storehouse';

  @override
  String get appTagline => 'Everything in its place.';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to take a look inside your storage.';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'Enter your username';

  @override
  String get usernameRequired => 'Enter a username';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get passwordRequired => 'Enter a password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get wrongPassword => 'That password is not correct.';

  @override
  String get demoAccess => 'Demo access';

  @override
  String demoHint(String password) {
    return 'Use any username and password $password. You will stay signed in.';
  }

  @override
  String get accountMenu => 'Account menu';

  @override
  String get activityLog => 'Activity log';

  @override
  String get manageUsers => 'Manage users';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get logOut => 'Log out';

  @override
  String get addItemTooltip => 'Add item';

  @override
  String get settingsSubtitle => 'Customize your workspace and defaults.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get settingsDefaults => 'Inventory defaults';

  @override
  String get settingsLowStock => 'Default low-stock threshold';

  @override
  String get settingsLowStockHint => 'Suggested reorder level for new items.';

  @override
  String get settingsExpiryWindow => 'Expiry warning window (days)';

  @override
  String get settingsExpiryWindowHint =>
      'Used for expiring-soon alerts and the expiry page.';

  @override
  String get settingsDefaultUnit => 'Default unit of measure';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get settingsSaveError => 'Could not save settings.';

  @override
  String get sessionLoadError => 'Could not load your saved login.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get navOverview => 'Overview';

  @override
  String get navStorage => 'Storage';

  @override
  String get navLocations => 'Locations';

  @override
  String get navMovements => 'Movements';

  @override
  String get navCounts => 'Counts';

  @override
  String get navReports => 'Reports';

  @override
  String get overviewTitle => 'Warehouse dashboard';

  @override
  String get overviewSubtitle => 'A live view of stock, value, and activity.';

  @override
  String get metricItems => 'ITEMS';

  @override
  String get metricTotalUnits => 'TOTAL UNITS';

  @override
  String get metricStockValue => 'STOCK VALUE';

  @override
  String get metricLowStock => 'LOW STOCK';

  @override
  String get metricExpiringSoon => 'EXPIRING SOON';

  @override
  String get metricTodayIn => 'TODAY\'S IN';

  @override
  String get metricTodayOut => 'TODAY\'S OUT';

  @override
  String get reviewExpiryAlerts => 'Review expiry alerts';

  @override
  String get lowStockHeading => 'Low stock';

  @override
  String lowStockItemCount(int count) {
    return '$count item(s)';
  }

  @override
  String lowStockSubtitle(int stock, String unit, int min) {
    return '$stock $unit remaining · reorder at $min';
  }

  @override
  String get receive => 'Receive';

  @override
  String get recentlyAdded => 'Recently added';

  @override
  String get seeAll => 'See all';

  @override
  String get byCategory => 'By category';

  @override
  String get byCategoryEmpty => 'Categories will appear as you add items.';

  @override
  String get byLocation => 'By location';

  @override
  String get byLocationEmpty =>
      'Stock locations will appear as you receive stock.';

  @override
  String categoryChip(String category, int count) {
    return '$category · $count';
  }

  @override
  String locationChip(String location, int quantity) {
    return '$location · $quantity units';
  }

  @override
  String get recentMovements => 'Recent movements';

  @override
  String get recentMovementsEmpty =>
      'Stock activity will appear here as you record movements.';

  @override
  String get storageTitle => 'Inside your storage';

  @override
  String get storageSubtitle => 'Browse your items and update their details.';

  @override
  String get searchItems => 'Search items';

  @override
  String get searchItemsHint => 'Search name, category, location, or notes';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get allItems => 'All items';

  @override
  String itemCount(int count) {
    return '$count items';
  }

  @override
  String get sortItems => 'Sort items';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortName => 'Name A–Z';

  @override
  String get sortQuantity => 'Quantity';

  @override
  String get itemLowStock => 'Low stock';

  @override
  String deleteItemTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteItemMessage => 'You can undo this from the next message.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String editItemTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String get tapForDetails => 'Tap for details.';

  @override
  String get tapForDetailsSwipe => 'Tap for details. Swipe left to delete.';

  @override
  String itemSemantics(
    String name,
    int stock,
    String unit,
    String category,
    String location,
  ) {
    return 'Item $name, current stock $stock $unit, category $category, location $location.';
  }

  @override
  String get emptyNoMatchTitle => 'No matching items';

  @override
  String get emptyNoMatchBody => 'Try another name, category, or location.';

  @override
  String get emptyNoItemsTitle => 'Nothing in storage yet';

  @override
  String get emptyNoItemsBody => 'Add your first item to start keeping track.';

  @override
  String get emptyAddFirstItem => 'Add your first item';

  @override
  String get unitPiece => 'Piece';

  @override
  String get unitBox => 'Box';

  @override
  String get unitCarton => 'Carton';

  @override
  String get unitPallet => 'Pallet';

  @override
  String get unitKilogram => 'Kilogram (kg)';

  @override
  String get unitLiter => 'Liter (L)';

  @override
  String get movementOpeningBalance => 'Opening balance';

  @override
  String get movementIn => 'IN';

  @override
  String get movementOut => 'OUT';

  @override
  String get movementTransfer => 'TRANSFER';

  @override
  String get movementAdjustment => 'ADJUSTMENT';

  @override
  String get levelWarehouse => 'Warehouse';

  @override
  String get levelZone => 'Zone';

  @override
  String get levelAisle => 'Aisle';

  @override
  String get levelShelf => 'Shelf';

  @override
  String get levelBin => 'Bin';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleStorekeeper => 'Storekeeper';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get categoryGeneral => 'General';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get categoryFurniture => 'Furniture';

  @override
  String get categoryTools => 'Tools';

  @override
  String get categoryClothing => 'Clothing';

  @override
  String get categoryDocuments => 'Documents';

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryAll => 'All';

  @override
  String get partySupplier => 'Supplier';

  @override
  String get partyCustomer => 'Customer';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsSubtitle =>
      'Review current inventory, stock value, movement, and expiry reports.';

  @override
  String get reportLabel => 'Report';

  @override
  String get reportNoOut => 'No OUT in';

  @override
  String get reportExpiryWindow => 'Expiry window';

  @override
  String get exportExcel => 'Export Excel';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String reportRows(int count) {
    return '$count rows';
  }

  @override
  String get reportEmpty => 'No records match this report.';

  @override
  String daysCount(int days) {
    return '$days days';
  }

  @override
  String get reportStockByItem => 'Current stock by item';

  @override
  String get reportStockByLocation => 'Current stock by location';

  @override
  String get reportStockValue => 'Stock value by category';

  @override
  String get reportMovements => 'Movements by date range';

  @override
  String get reportSlowMoving => 'Slow-moving and dead stock';

  @override
  String get reportLowStock => 'Low stock';

  @override
  String get reportExpiring => 'Expiring stock';

  @override
  String get shareUnavailable =>
      'File sharing is not available on this device.';

  @override
  String get shareFailed => 'Could not share the report.';

  @override
  String get shareUnsupported =>
      'File sharing is not supported on this device.';

  @override
  String get expiryTitle => 'Expiry & batches';

  @override
  String get expiryChangeWindow => 'Change expiry window';

  @override
  String expiryNextDays(int days) {
    return 'Next $days days';
  }

  @override
  String expiringSoonTab(int count) {
    return 'Expiring soon ($count)';
  }

  @override
  String expiredTab(int count) {
    return 'Expired ($count)';
  }

  @override
  String noBatchesExpiring(int days) {
    return 'No batches expiring in the next $days days.';
  }

  @override
  String get noExpiredBatches => 'No expired stock batches.';

  @override
  String get unknownItem => 'Unknown item';

  @override
  String get expiredLabel => 'Expired';

  @override
  String get expiresLabel => 'Expires';

  @override
  String expiryBatchSubtitle(
    String batch,
    int quantity,
    String unit,
    String location,
    String status,
    String date,
  ) {
    return '$batch · $quantity $unit\n$location · $status $date';
  }

  @override
  String get roleCannotEditInventory =>
      'Your role cannot edit inventory items.';

  @override
  String itemAddedToStorage(String name) {
    return '$name added to storage';
  }

  @override
  String itemUpdated(String name) {
    return '$name updated';
  }

  @override
  String get barcodeMultipleMatches =>
      'More than one item matches this barcode. Check the item barcodes.';

  @override
  String get unknownBarcode => 'Unknown barcode';

  @override
  String unknownBarcodePrompt(String code) {
    return 'No item matches \"$code\". Would you like to create one with this barcode?';
  }

  @override
  String get createItem => 'Create item';

  @override
  String barcodeFoundPrompt(String sku) {
    return 'Barcode found for $sku. Choose what you want to do.';
  }

  @override
  String get viewItem => 'View item';

  @override
  String get issue => 'Issue';

  @override
  String get movementRecorded => 'Movement recorded.';

  @override
  String get roleCannotRecordMovements =>
      'Your role cannot record stock movements.';

  @override
  String get roleCannotManageContacts =>
      'Your role cannot manage supplier/customer records.';

  @override
  String get onlyAdminCanManageRoles => 'Only an admin can manage user roles.';

  @override
  String get roleCannotChangeStock => 'Your role cannot change stock.';

  @override
  String get roleCannotManageLocations => 'Your role cannot manage locations.';

  @override
  String get invalidLocation => 'Invalid location.';

  @override
  String get roleCannotArchiveItems =>
      'Your role cannot archive inventory items.';

  @override
  String itemDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get undo => 'Undo';

  @override
  String itemRestored(String name) {
    return '$name restored';
  }

  @override
  String get storageLoadError => 'Could not load your storage.';

  @override
  String get storageLoadErrorBody =>
      'Your items could not be opened. Check your storage and try again.';

  @override
  String get alertErrorFallback => 'Could not show a local inventory alert.';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoCameraUnavailable =>
      'Camera access is not available on this device.';

  @override
  String get photoGalleryFailed => 'Could not open the photo gallery.';

  @override
  String get photoUnsupported =>
      'Photo selection is not supported on this platform.';

  @override
  String get addItemTitle => 'Add an item';

  @override
  String get addItemSubtitle =>
      'Record the item details and its opening stock.';

  @override
  String get editItemTitle => 'Edit item';

  @override
  String get editItemSubtitle =>
      'Update item details. Stock changes are recorded separately.';

  @override
  String fieldRequired(String label) {
    return '$label is required';
  }

  @override
  String fieldInvalidPrice(String label) {
    return 'Enter a valid $label of 0 or more';
  }

  @override
  String fieldInvalidInteger(String label) {
    return 'Enter a whole number of 0 or more for $label';
  }

  @override
  String get itemNameLabel => 'Item name';

  @override
  String get skuLabel => 'SKU';

  @override
  String get skuHelper => 'Leave blank to generate a unique SKU.';

  @override
  String get skuInvalid => 'Use 3–32 letters, numbers, dots, or hyphens';

  @override
  String get barcodeOptional => 'Barcode (optional)';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get categoryLabel => 'Category';

  @override
  String get unitLabel => 'Unit';

  @override
  String get baseUnitLabel => 'Base unit';

  @override
  String get conversionLabel => 'Base units per selected unit';

  @override
  String get conversionHelper => 'Example: 1 carton = 24 pieces.';

  @override
  String get conversionInvalid => 'Enter a conversion factor greater than 0';

  @override
  String get costPriceLabel => 'Cost price';

  @override
  String get sellingPriceLabel => 'Selling price';

  @override
  String get costPriceField => 'cost price';

  @override
  String get sellingPriceField => 'selling price';

  @override
  String openingStockLabel(String unit) {
    return 'Opening stock ($unit)';
  }

  @override
  String get openingStockHelper =>
      'Saved as an Opening balance stock movement.';

  @override
  String get openingStockField => 'opening stock';

  @override
  String get minStockLabel => 'Minimum stock / reorder level (optional)';

  @override
  String get minStockField => 'minimum stock';

  @override
  String get preferredBinLabel => 'Preferred bin for new stock';

  @override
  String get preferredBinHelper =>
      'Stock can be stored in multiple bins; opening stock is assigned to this bin.';

  @override
  String get chooseBinError => 'Choose a bin location';

  @override
  String get selectLocation => 'Select a location';

  @override
  String get choose => 'Choose';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saveItem => 'Save item';

  @override
  String get inventoryLabel => 'Inventory';

  @override
  String get archivedItem => 'Archived item';

  @override
  String itemCountOne(int count) {
    return '$count item';
  }

  @override
  String get chartMovements14d => 'Movements · last 14 days';

  @override
  String get chartNoMovements => 'No IN or OUT movements in this period.';

  @override
  String get chartStockValueTitle => 'Stock value by category';

  @override
  String get chartStockValueEmpty =>
      'Stock value appears as items are received.';

  @override
  String itemCardSubtitle(String category, String location) {
    return '$category  ·  $location';
  }

  @override
  String get itemNotFound => 'This item is no longer in storage.';

  @override
  String get backToStorage => 'Back to storage';

  @override
  String get itemLoadError => 'Could not load this item.';

  @override
  String get itemDetailsTitle => 'Item details';

  @override
  String get currentStock => 'Current stock';

  @override
  String reorderAt(int min) {
    return 'Reorder when stock reaches $min or less';
  }

  @override
  String get addStockAtLocation => 'Add stock at a location';

  @override
  String get stockByLocation => 'Stock by location';

  @override
  String get noStockMovementsForItem =>
      'No stock movements have been recorded for this item.';

  @override
  String get recordMovement => 'Record movement';

  @override
  String get transfer => 'Transfer';

  @override
  String get adjust => 'Adjust';

  @override
  String get movementHistory => 'Movement history';

  @override
  String get noMovementsForItem => 'No movements recorded for this item yet.';

  @override
  String get barcodeLabel => 'Barcode';

  @override
  String get itemLabel => 'Item';

  @override
  String get itemLabelSubtitle =>
      'Create a QR and barcode label for this item.';

  @override
  String get unitOfMeasureLabel => 'Unit of measure';

  @override
  String get unitConversionLabel => 'Unit conversion';

  @override
  String unitConversionValue(String unit, String factor, String baseUnit) {
    return '1 $unit = $factor $baseUnit';
  }

  @override
  String get currentStockValue => 'Current stock value';

  @override
  String get notesLabel => 'Notes';

  @override
  String decreaseStockAt(String path) {
    return 'Decrease stock at $path';
  }

  @override
  String increaseStockAt(String path) {
    return 'Increase stock at $path';
  }

  @override
  String movementRef(String value) {
    return 'Ref: $value';
  }

  @override
  String movementParty(String value) {
    return 'Party: $value';
  }

  @override
  String movementBatch(String value) {
    return 'Batch: $value';
  }

  @override
  String movementExpiry(String date) {
    return 'Expiry: $date';
  }

  @override
  String movementQtyMoved(int quantity) {
    return '$quantity moved';
  }

  @override
  String get shareLabelPdf => 'Share label PDF';

  @override
  String get printLabel => 'Print label';

  @override
  String labelActionFailed(String message) {
    return 'Could not complete the label action: $message';
  }

  @override
  String get addStock => 'Add stock';

  @override
  String get quantityToAdd => 'Quantity to add';

  @override
  String get quantityGreaterThanZero =>
      'Enter a whole number greater than zero';

  @override
  String get locationPickerTitle => 'Choose a bin location';

  @override
  String get searchLocations => 'Search locations';

  @override
  String get searchLocationsHint => 'Search any part of the location path';

  @override
  String get clearLocationSearch => 'Clear location search';

  @override
  String get noMatchingBins => 'No matching bin locations.';

  @override
  String useLocation(String path) {
    return 'Use $path';
  }

  @override
  String get noLocationsHint =>
      'Create a warehouse and its zones, aisles, shelves, and bins first.';

  @override
  String get activityLogLoadError => 'Could not load the activity log.';

  @override
  String get activityLogEmpty => 'No activity recorded yet.';

  @override
  String get scanItemBarcode => 'Scan item barcode';

  @override
  String get enterBarcodeManually => 'Enter barcode manually';

  @override
  String get cameraUnavailableMessage =>
      'Camera is unavailable. You can enter the barcode instead.';

  @override
  String get enterBarcode => 'Enter barcode';

  @override
  String get placeBarcodeInFrame => 'Place the barcode inside the frame.';

  @override
  String get barcodeOrSku => 'Barcode or SKU';

  @override
  String get continueLabel => 'Continue';

  @override
  String get enterBarcodeOrSku => 'Enter a barcode or SKU.';

  @override
  String get userRolesTitle => 'User roles';

  @override
  String get addLocalUser => 'Add local user';

  @override
  String get localUsersHint =>
      'Local demo users all sign in with password 123. This role setup is for local testing, not production security.';

  @override
  String couldNotLoadUsers(String error) {
    return 'Could not load users: $error';
  }

  @override
  String userRoleYou(String role) {
    return '$role · You';
  }

  @override
  String savedUserRole(String username, String role) {
    return 'Saved $username as $role.';
  }

  @override
  String get invalidUser => 'Invalid user.';

  @override
  String get roleLabel => 'Role';

  @override
  String get saveUser => 'Save user';

  @override
  String get warehouseLocationsTitle => 'Warehouse locations';

  @override
  String get warehouseLocationsSubtitle =>
      'Organize stock through warehouses, zones, aisles, shelves, and bins.';

  @override
  String get addWarehouse => 'Add warehouse';

  @override
  String get archivedFilter => 'Archived';

  @override
  String get archivedTag => 'Archived';

  @override
  String get noWarehousesYet =>
      'No warehouses yet. Add one to start building your location tree.';

  @override
  String get noActiveWarehouses =>
      'No active warehouses. Add a warehouse to start.';

  @override
  String addLocationLevel(String level) {
    return 'Add $level';
  }

  @override
  String editLocationLevel(String level) {
    return 'Edit $level';
  }

  @override
  String archiveLocationTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveLocationMessage =>
      'Archived locations are hidden from the location picker. You can restore them later.';

  @override
  String get archiveAction => 'Archive';

  @override
  String get editAction => 'Edit';

  @override
  String get restoreAction => 'Restore';

  @override
  String get locationNameLabel => 'Name';

  @override
  String get locationNameRequired => 'Enter a location name';

  @override
  String get saveAction => 'Save';

  @override
  String get locationActionsTooltip => 'Location actions';

  @override
  String get noChildLocations => 'No child locations';

  @override
  String get stockMovementsTitle => 'Stock movements';

  @override
  String get stockMovementsSubtitle =>
      'Record every stock change and review its history.';

  @override
  String get adjustmentLabel => 'Adjustment';

  @override
  String get suppliersCustomers => 'Suppliers & customers';

  @override
  String get filtersTitle => 'Filters';

  @override
  String filtersActive(String filters) {
    return 'Filters · $filters';
  }

  @override
  String get filterMovementType => 'Movement type';

  @override
  String get allTypes => 'All types';

  @override
  String get allLocations => 'All locations';

  @override
  String get dateRange => 'Date range';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get historyHeading => 'History';

  @override
  String get refreshMovements => 'Refresh movements';

  @override
  String get noStockMovementsYet => 'No stock movements yet';

  @override
  String get noMovementsMatchFilters => 'No movements match these filters';

  @override
  String get noStockMovementsBody =>
      'Receive, issue, transfer, or adjust stock to build your history.';

  @override
  String get noMovementsMatchBody => 'Try changing or clearing the filters.';

  @override
  String get locationLabel => 'Location';

  @override
  String get dateLabel => 'Date';

  @override
  String get archivedSuffix => ' (archived)';

  @override
  String addParty(String type) {
    return 'Add $type';
  }

  @override
  String editParty(String type) {
    return 'Edit $type';
  }

  @override
  String get suppliersPlural => 'Suppliers';

  @override
  String get customersPlural => 'Customers';

  @override
  String get activeFilter => 'Active';

  @override
  String noArchivedParty(String type) {
    return 'No archived ${type}s';
  }

  @override
  String noPartyYet(String type) {
    return 'No ${type}s yet';
  }

  @override
  String get partyAddContactHint =>
      'Add a contact to attach it to stock movements.';

  @override
  String editPartyTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String restorePartyTooltip(String name) {
    return 'Restore $name';
  }

  @override
  String archivePartyTooltip(String name) {
    return 'Archive $name';
  }

  @override
  String get partiesLoadError => 'Could not load suppliers and customers.';

  @override
  String get noContactDetails => 'No contact details';

  @override
  String archivePartyTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archivePartyMessage =>
      'Past movements will keep their saved contact details.';

  @override
  String get partyName => 'Name';

  @override
  String get partyNameRequired => 'Enter a name.';

  @override
  String get partyPhone => 'Phone';

  @override
  String get partyEmail => 'Email';

  @override
  String get partyEmailInvalid => 'Enter a valid email address.';

  @override
  String get partyAddress => 'Address';

  @override
  String get partyNotes => 'Notes';

  @override
  String get saveContact => 'Save contact';

  @override
  String get stockCountsTitle => 'Stock counts';

  @override
  String get stockCountsSubtitle =>
      'Count a warehouse or any location. Confirming a count records adjustment movements for the differences.';

  @override
  String get startStockCount => 'Start stock count';

  @override
  String get countHistory => 'Count history';

  @override
  String get noStockCountsYet => 'No stock counts yet. Start a count to begin.';

  @override
  String get entireWarehouse => 'Entire warehouse';

  @override
  String get archivedLocation => 'Archived location';

  @override
  String countProgress(int completed, int total) {
    return '$completed/$total counted';
  }

  @override
  String itemsCounted(int completed, int total) {
    return '$completed/$total items counted';
  }

  @override
  String get countCompleted => 'Completed';

  @override
  String get countInProgress => 'In progress';

  @override
  String get createActiveBinBeforeCounting =>
      'Create an active bin location before counting.';

  @override
  String get countScope => 'Count scope';

  @override
  String get startAction => 'Start';

  @override
  String get completedStockCount => 'Completed stock count';

  @override
  String get stockCountTitle => 'Stock count';

  @override
  String get addItemBin => 'Add item / bin';

  @override
  String get scanItem => 'Scan item';

  @override
  String get noStockInScope =>
      'No stock is currently recorded in this scope. Add an item and bin to count found stock.';

  @override
  String get saveProgress => 'Save progress';

  @override
  String get confirmCount => 'Confirm count';

  @override
  String systemQuantity(int quantity) {
    return 'System quantity: $quantity';
  }

  @override
  String get countedQuantity => 'Counted quantity';

  @override
  String get enterPhysicalCount => 'Enter the physical count';

  @override
  String get notCountedYet => 'Not counted yet';

  @override
  String differenceLabel(String value) {
    return 'Difference: $value';
  }

  @override
  String get addActiveItemAndBin =>
      'Add an active item and bin before counting.';

  @override
  String get noActiveItemMatchesBarcode =>
      'No active item matches that barcode.';

  @override
  String get stockCountProgressSaved => 'Stock count progress saved.';

  @override
  String get enterCountedQuantityForAll =>
      'Enter a counted quantity for every item first.';

  @override
  String get confirmStockCountTitle => 'Confirm stock count?';

  @override
  String get confirmStockCountMessage =>
      'Differences will be recorded as count-correction movements. This action cannot be undone.';

  @override
  String get keepCounting => 'Keep counting';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get enterWholeZeroOrGreater => 'Enter a whole number zero or greater.';

  @override
  String get addItemToCount => 'Add item to count';

  @override
  String get binLabel => 'Bin';

  @override
  String get addAction => 'Add';

  @override
  String get chooseScannedItemBin => 'Choose the scanned item bin';

  @override
  String get recordStockMovement => 'Record stock movement';

  @override
  String get addActiveItemBeforeRecording =>
      'Add an active item before recording stock.';

  @override
  String get createActiveBinBeforeRecording =>
      'Create an active bin location before recording stock.';

  @override
  String get chooseItem => 'Choose an item.';

  @override
  String get adjustmentDirection => 'Adjustment direction';

  @override
  String get removeStock => 'Remove stock';

  @override
  String get fromLocation => 'From location';

  @override
  String get toLocation => 'To location';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get quantityGreaterThanZeroError =>
      'Enter a quantity greater than zero.';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get chooseReason => 'Choose a reason.';

  @override
  String get enterReason => 'Enter a reason.';

  @override
  String get referenceOptional => 'Reference number (optional)';

  @override
  String get batchLotOptional => 'Batch / lot number (optional)';

  @override
  String get addExpiryDateOptional => 'Add expiry date (optional)';

  @override
  String expiryDateValue(String date) {
    return 'Expiry date: $date';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get savingLabel => 'Saving…';

  @override
  String get saveMovement => 'Save movement';

  @override
  String chooseField(String label) {
    return 'Choose a $label.';
  }

  @override
  String partyTypeOptional(String type) {
    return '$type (optional)';
  }

  @override
  String get addContactsFromMovements => 'Add contacts from the Movements tab.';

  @override
  String get noneOption => 'None';

  @override
  String get noStockBatchesAvailable =>
      'No stock batches are available in the selected location.';

  @override
  String get batchToUse => 'Batch to use';

  @override
  String get batchSuggestionHelper => 'Suggested in FEFO order, then FIFO.';

  @override
  String get noExpiry => 'no expiry';

  @override
  String expiryShort(String date) {
    return 'exp $date';
  }

  @override
  String batchOptionLabel(String batch, int quantity, String expiry) {
    return '$batch · $quantity · $expiry';
  }

  @override
  String get checkMovementDetails => 'Check the movement details.';

  @override
  String get adjustDamaged => 'Damaged';

  @override
  String get adjustExpired => 'Expired';

  @override
  String get adjustLost => 'Lost';

  @override
  String get adjustFound => 'Found';

  @override
  String get adjustCountCorrection => 'Count correction';

  @override
  String get colCostPerUnit => 'Cost per unit';

  @override
  String get colStockValue => 'Stock value';

  @override
  String get colItemCount => 'Item count';

  @override
  String get colTotalUnits => 'Total units';

  @override
  String get colType => 'Type';

  @override
  String get colReference => 'Reference';

  @override
  String get colCreatedBy => 'Created by';

  @override
  String get colLastOut => 'Last OUT';

  @override
  String get colDaysSinceOut => 'Days since OUT';

  @override
  String get colReorderLevel => 'Reorder level';

  @override
  String get colShortage => 'Shortage';

  @override
  String get colLocations => 'Locations';

  @override
  String get colBatchLot => 'Batch / lot';

  @override
  String get colExpiryDate => 'Expiry date';

  @override
  String get colDaysRemaining => 'Days remaining';
}
