import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Storehouse'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Everything in its place.'**
  String get appTagline;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to take a look inside your storage.'**
  String get loginSubtitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get usernameHint;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a username'**
  String get usernameRequired;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get passwordRequired;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is not correct.'**
  String get wrongPassword;

  /// No description provided for @demoAccess.
  ///
  /// In en, this message translates to:
  /// **'Demo access'**
  String get demoAccess;

  /// No description provided for @demoHint.
  ///
  /// In en, this message translates to:
  /// **'Use any username and password {password}. You will stay signed in.'**
  String demoHint(String password);

  /// No description provided for @accountMenu.
  ///
  /// In en, this message translates to:
  /// **'Account menu'**
  String get accountMenu;

  /// No description provided for @activityLog.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityLog;

  /// No description provided for @manageUsers.
  ///
  /// In en, this message translates to:
  /// **'Manage users'**
  String get manageUsers;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @addItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItemTooltip;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize your workspace and defaults.'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @settingsDefaults.
  ///
  /// In en, this message translates to:
  /// **'Inventory defaults'**
  String get settingsDefaults;

  /// No description provided for @settingsLowStock.
  ///
  /// In en, this message translates to:
  /// **'Default low-stock threshold'**
  String get settingsLowStock;

  /// No description provided for @settingsLowStockHint.
  ///
  /// In en, this message translates to:
  /// **'Suggested reorder level for new items.'**
  String get settingsLowStockHint;

  /// No description provided for @settingsExpiryWindow.
  ///
  /// In en, this message translates to:
  /// **'Expiry warning window (days)'**
  String get settingsExpiryWindow;

  /// No description provided for @settingsExpiryWindowHint.
  ///
  /// In en, this message translates to:
  /// **'Used for expiring-soon alerts and the expiry page.'**
  String get settingsExpiryWindowHint;

  /// No description provided for @settingsDefaultUnit.
  ///
  /// In en, this message translates to:
  /// **'Default unit of measure'**
  String get settingsDefaultUnit;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings.'**
  String get settingsSaveError;

  /// No description provided for @sessionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your saved login.'**
  String get sessionLoadError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get navStorage;

  /// No description provided for @navLocations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get navLocations;

  /// No description provided for @navMovements.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get navMovements;

  /// No description provided for @navCounts.
  ///
  /// In en, this message translates to:
  /// **'Counts'**
  String get navCounts;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouse dashboard'**
  String get overviewTitle;

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A live view of stock, value, and activity.'**
  String get overviewSubtitle;

  /// No description provided for @metricItems.
  ///
  /// In en, this message translates to:
  /// **'ITEMS'**
  String get metricItems;

  /// No description provided for @metricTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'TOTAL UNITS'**
  String get metricTotalUnits;

  /// No description provided for @metricStockValue.
  ///
  /// In en, this message translates to:
  /// **'STOCK VALUE'**
  String get metricStockValue;

  /// No description provided for @metricLowStock.
  ///
  /// In en, this message translates to:
  /// **'LOW STOCK'**
  String get metricLowStock;

  /// No description provided for @metricExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'EXPIRING SOON'**
  String get metricExpiringSoon;

  /// No description provided for @metricTodayIn.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S IN'**
  String get metricTodayIn;

  /// No description provided for @metricTodayOut.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S OUT'**
  String get metricTodayOut;

  /// No description provided for @reviewExpiryAlerts.
  ///
  /// In en, this message translates to:
  /// **'Review expiry alerts'**
  String get reviewExpiryAlerts;

  /// No description provided for @lowStockHeading.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStockHeading;

  /// No description provided for @lowStockItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s)'**
  String lowStockItemCount(int count);

  /// No description provided for @lowStockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{stock} {unit} remaining · reorder at {min}'**
  String lowStockSubtitle(int stock, String unit, int min);

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get recentlyAdded;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @byCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Categories will appear as you add items.'**
  String get byCategoryEmpty;

  /// No description provided for @byLocation.
  ///
  /// In en, this message translates to:
  /// **'By location'**
  String get byLocation;

  /// No description provided for @byLocationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stock locations will appear as you receive stock.'**
  String get byLocationEmpty;

  /// No description provided for @categoryChip.
  ///
  /// In en, this message translates to:
  /// **'{category} · {count}'**
  String categoryChip(String category, int count);

  /// No description provided for @locationChip.
  ///
  /// In en, this message translates to:
  /// **'{location} · {quantity} units'**
  String locationChip(String location, int quantity);

  /// No description provided for @recentMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent movements'**
  String get recentMovements;

  /// No description provided for @recentMovementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stock activity will appear here as you record movements.'**
  String get recentMovementsEmpty;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Inside your storage'**
  String get storageTitle;

  /// No description provided for @storageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse your items and update their details.'**
  String get storageSubtitle;

  /// No description provided for @searchItems.
  ///
  /// In en, this message translates to:
  /// **'Search items'**
  String get searchItems;

  /// No description provided for @searchItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, category, location, or notes'**
  String get searchItemsHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get allItems;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemCount(int count);

  /// No description provided for @sortItems.
  ///
  /// In en, this message translates to:
  /// **'Sort items'**
  String get sortItems;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortName;

  /// No description provided for @sortQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get sortQuantity;

  /// No description provided for @itemLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get itemLowStock;

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteItemTitle(String name);

  /// No description provided for @deleteItemMessage.
  ///
  /// In en, this message translates to:
  /// **'You can undo this from the next message.'**
  String get deleteItemMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @editItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editItemTooltip(String name);

  /// No description provided for @tapForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap for details.'**
  String get tapForDetails;

  /// No description provided for @tapForDetailsSwipe.
  ///
  /// In en, this message translates to:
  /// **'Tap for details. Swipe left to delete.'**
  String get tapForDetailsSwipe;

  /// No description provided for @itemSemantics.
  ///
  /// In en, this message translates to:
  /// **'Item {name}, current stock {stock} {unit}, category {category}, location {location}.'**
  String itemSemantics(
    String name,
    int stock,
    String unit,
    String category,
    String location,
  );

  /// No description provided for @emptyNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get emptyNoMatchTitle;

  /// No description provided for @emptyNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another name, category, or location.'**
  String get emptyNoMatchBody;

  /// No description provided for @emptyNoItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in storage yet'**
  String get emptyNoItemsTitle;

  /// No description provided for @emptyNoItemsBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first item to start keeping track.'**
  String get emptyNoItemsBody;

  /// No description provided for @emptyAddFirstItem.
  ///
  /// In en, this message translates to:
  /// **'Add your first item'**
  String get emptyAddFirstItem;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get unitPiece;

  /// No description provided for @unitBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get unitBox;

  /// No description provided for @unitCarton.
  ///
  /// In en, this message translates to:
  /// **'Carton'**
  String get unitCarton;

  /// No description provided for @unitPallet.
  ///
  /// In en, this message translates to:
  /// **'Pallet'**
  String get unitPallet;

  /// No description provided for @unitKilogram.
  ///
  /// In en, this message translates to:
  /// **'Kilogram (kg)'**
  String get unitKilogram;

  /// No description provided for @unitLiter.
  ///
  /// In en, this message translates to:
  /// **'Liter (L)'**
  String get unitLiter;

  /// No description provided for @movementOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get movementOpeningBalance;

  /// No description provided for @movementIn.
  ///
  /// In en, this message translates to:
  /// **'IN'**
  String get movementIn;

  /// No description provided for @movementOut.
  ///
  /// In en, this message translates to:
  /// **'OUT'**
  String get movementOut;

  /// No description provided for @movementTransfer.
  ///
  /// In en, this message translates to:
  /// **'TRANSFER'**
  String get movementTransfer;

  /// No description provided for @movementAdjustment.
  ///
  /// In en, this message translates to:
  /// **'ADJUSTMENT'**
  String get movementAdjustment;

  /// No description provided for @levelWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get levelWarehouse;

  /// No description provided for @levelZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get levelZone;

  /// No description provided for @levelAisle.
  ///
  /// In en, this message translates to:
  /// **'Aisle'**
  String get levelAisle;

  /// No description provided for @levelShelf.
  ///
  /// In en, this message translates to:
  /// **'Shelf'**
  String get levelShelf;

  /// No description provided for @levelBin.
  ///
  /// In en, this message translates to:
  /// **'Bin'**
  String get levelBin;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleStorekeeper.
  ///
  /// In en, this message translates to:
  /// **'Storekeeper'**
  String get roleStorekeeper;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// No description provided for @categoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get categoryGeneral;

  /// No description provided for @categoryElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronics;

  /// No description provided for @categoryFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get categoryFurniture;

  /// No description provided for @categoryTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get categoryTools;

  /// No description provided for @categoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get categoryClothing;

  /// No description provided for @categoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get categoryDocuments;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @partySupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get partySupplier;

  /// No description provided for @partyCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get partyCustomer;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review current inventory, stock value, movement, and expiry reports.'**
  String get reportsSubtitle;

  /// No description provided for @reportLabel.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportLabel;

  /// No description provided for @reportNoOut.
  ///
  /// In en, this message translates to:
  /// **'No OUT in'**
  String get reportNoOut;

  /// No description provided for @reportExpiryWindow.
  ///
  /// In en, this message translates to:
  /// **'Expiry window'**
  String get reportExpiryWindow;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @reportRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String reportRows(int count);

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records match this report.'**
  String get reportEmpty;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String daysCount(int days);

  /// No description provided for @reportStockByItem.
  ///
  /// In en, this message translates to:
  /// **'Current stock by item'**
  String get reportStockByItem;

  /// No description provided for @reportStockByLocation.
  ///
  /// In en, this message translates to:
  /// **'Current stock by location'**
  String get reportStockByLocation;

  /// No description provided for @reportStockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value by category'**
  String get reportStockValue;

  /// No description provided for @reportMovements.
  ///
  /// In en, this message translates to:
  /// **'Movements by date range'**
  String get reportMovements;

  /// No description provided for @reportSlowMoving.
  ///
  /// In en, this message translates to:
  /// **'Slow-moving and dead stock'**
  String get reportSlowMoving;

  /// No description provided for @reportLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get reportLowStock;

  /// No description provided for @reportExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring stock'**
  String get reportExpiring;

  /// No description provided for @shareUnavailable.
  ///
  /// In en, this message translates to:
  /// **'File sharing is not available on this device.'**
  String get shareUnavailable;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the report.'**
  String get shareFailed;

  /// No description provided for @shareUnsupported.
  ///
  /// In en, this message translates to:
  /// **'File sharing is not supported on this device.'**
  String get shareUnsupported;

  /// No description provided for @expiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Expiry & batches'**
  String get expiryTitle;

  /// No description provided for @expiryChangeWindow.
  ///
  /// In en, this message translates to:
  /// **'Change expiry window'**
  String get expiryChangeWindow;

  /// No description provided for @expiryNextDays.
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String expiryNextDays(int days);

  /// No description provided for @expiringSoonTab.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon ({count})'**
  String expiringSoonTab(int count);

  /// No description provided for @expiredTab.
  ///
  /// In en, this message translates to:
  /// **'Expired ({count})'**
  String expiredTab(int count);

  /// No description provided for @noBatchesExpiring.
  ///
  /// In en, this message translates to:
  /// **'No batches expiring in the next {days} days.'**
  String noBatchesExpiring(int days);

  /// No description provided for @noExpiredBatches.
  ///
  /// In en, this message translates to:
  /// **'No expired stock batches.'**
  String get noExpiredBatches;

  /// No description provided for @unknownItem.
  ///
  /// In en, this message translates to:
  /// **'Unknown item'**
  String get unknownItem;

  /// No description provided for @expiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredLabel;

  /// No description provided for @expiresLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expiresLabel;

  /// No description provided for @expiryBatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{batch} · {quantity} {unit}\n{location} · {status} {date}'**
  String expiryBatchSubtitle(
    String batch,
    int quantity,
    String unit,
    String location,
    String status,
    String date,
  );

  /// No description provided for @roleCannotEditInventory.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot edit inventory items.'**
  String get roleCannotEditInventory;

  /// No description provided for @itemAddedToStorage.
  ///
  /// In en, this message translates to:
  /// **'{name} added to storage'**
  String itemAddedToStorage(String name);

  /// No description provided for @itemUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} updated'**
  String itemUpdated(String name);

  /// No description provided for @barcodeMultipleMatches.
  ///
  /// In en, this message translates to:
  /// **'More than one item matches this barcode. Check the item barcodes.'**
  String get barcodeMultipleMatches;

  /// No description provided for @unknownBarcode.
  ///
  /// In en, this message translates to:
  /// **'Unknown barcode'**
  String get unknownBarcode;

  /// No description provided for @unknownBarcodePrompt.
  ///
  /// In en, this message translates to:
  /// **'No item matches \"{code}\". Would you like to create one with this barcode?'**
  String unknownBarcodePrompt(String code);

  /// No description provided for @createItem.
  ///
  /// In en, this message translates to:
  /// **'Create item'**
  String get createItem;

  /// No description provided for @barcodeFoundPrompt.
  ///
  /// In en, this message translates to:
  /// **'Barcode found for {sku}. Choose what you want to do.'**
  String barcodeFoundPrompt(String sku);

  /// No description provided for @viewItem.
  ///
  /// In en, this message translates to:
  /// **'View item'**
  String get viewItem;

  /// No description provided for @issue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get issue;

  /// No description provided for @movementRecorded.
  ///
  /// In en, this message translates to:
  /// **'Movement recorded.'**
  String get movementRecorded;

  /// No description provided for @roleCannotRecordMovements.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot record stock movements.'**
  String get roleCannotRecordMovements;

  /// No description provided for @roleCannotManageContacts.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot manage supplier/customer records.'**
  String get roleCannotManageContacts;

  /// No description provided for @onlyAdminCanManageRoles.
  ///
  /// In en, this message translates to:
  /// **'Only an admin can manage user roles.'**
  String get onlyAdminCanManageRoles;

  /// No description provided for @roleCannotChangeStock.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot change stock.'**
  String get roleCannotChangeStock;

  /// No description provided for @roleCannotManageLocations.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot manage locations.'**
  String get roleCannotManageLocations;

  /// No description provided for @invalidLocation.
  ///
  /// In en, this message translates to:
  /// **'Invalid location.'**
  String get invalidLocation;

  /// No description provided for @roleCannotArchiveItems.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot archive inventory items.'**
  String get roleCannotArchiveItems;

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String itemDeleted(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @itemRestored.
  ///
  /// In en, this message translates to:
  /// **'{name} restored'**
  String itemRestored(String name);

  /// No description provided for @storageLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your storage.'**
  String get storageLoadError;

  /// No description provided for @storageLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Your items could not be opened. Check your storage and try again.'**
  String get storageLoadErrorBody;

  /// No description provided for @alertErrorFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not show a local inventory alert.'**
  String get alertErrorFallback;

  /// No description provided for @photoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoGallery;

  /// No description provided for @photoCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera access is not available on this device.'**
  String get photoCameraUnavailable;

  /// No description provided for @photoGalleryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo gallery.'**
  String get photoGalleryFailed;

  /// No description provided for @photoUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Photo selection is not supported on this platform.'**
  String get photoUnsupported;

  /// No description provided for @addItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get addItemTitle;

  /// No description provided for @addItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record the item details and its opening stock.'**
  String get addItemSubtitle;

  /// No description provided for @editItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItemTitle;

  /// No description provided for @editItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update item details. Stock changes are recorded separately.'**
  String get editItemSubtitle;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{label} is required'**
  String fieldRequired(String label);

  /// No description provided for @fieldInvalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid {label} of 0 or more'**
  String fieldInvalidPrice(String label);

  /// No description provided for @fieldInvalidInteger.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of 0 or more for {label}'**
  String fieldInvalidInteger(String label);

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemNameLabel;

  /// No description provided for @skuLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get skuLabel;

  /// No description provided for @skuHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to generate a unique SKU.'**
  String get skuHelper;

  /// No description provided for @skuInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 3–32 letters, numbers, dots, or hyphens'**
  String get skuInvalid;

  /// No description provided for @barcodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Barcode (optional)'**
  String get barcodeOptional;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @baseUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Base unit'**
  String get baseUnitLabel;

  /// No description provided for @conversionLabel.
  ///
  /// In en, this message translates to:
  /// **'Base units per selected unit'**
  String get conversionLabel;

  /// No description provided for @conversionHelper.
  ///
  /// In en, this message translates to:
  /// **'Example: 1 carton = 24 pieces.'**
  String get conversionHelper;

  /// No description provided for @conversionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a conversion factor greater than 0'**
  String get conversionInvalid;

  /// No description provided for @costPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost price'**
  String get costPriceLabel;

  /// No description provided for @sellingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get sellingPriceLabel;

  /// No description provided for @costPriceField.
  ///
  /// In en, this message translates to:
  /// **'cost price'**
  String get costPriceField;

  /// No description provided for @sellingPriceField.
  ///
  /// In en, this message translates to:
  /// **'selling price'**
  String get sellingPriceField;

  /// No description provided for @openingStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening stock ({unit})'**
  String openingStockLabel(String unit);

  /// No description provided for @openingStockHelper.
  ///
  /// In en, this message translates to:
  /// **'Saved as an Opening balance stock movement.'**
  String get openingStockHelper;

  /// No description provided for @openingStockField.
  ///
  /// In en, this message translates to:
  /// **'opening stock'**
  String get openingStockField;

  /// No description provided for @minStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum stock / reorder level (optional)'**
  String get minStockLabel;

  /// No description provided for @minStockField.
  ///
  /// In en, this message translates to:
  /// **'minimum stock'**
  String get minStockField;

  /// No description provided for @preferredBinLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred bin for new stock'**
  String get preferredBinLabel;

  /// No description provided for @preferredBinHelper.
  ///
  /// In en, this message translates to:
  /// **'Stock can be stored in multiple bins; opening stock is assigned to this bin.'**
  String get preferredBinHelper;

  /// No description provided for @chooseBinError.
  ///
  /// In en, this message translates to:
  /// **'Choose a bin location'**
  String get chooseBinError;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select a location'**
  String get selectLocation;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saveItem.
  ///
  /// In en, this message translates to:
  /// **'Save item'**
  String get saveItem;

  /// No description provided for @inventoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryLabel;

  /// No description provided for @archivedItem.
  ///
  /// In en, this message translates to:
  /// **'Archived item'**
  String get archivedItem;

  /// No description provided for @itemCountOne.
  ///
  /// In en, this message translates to:
  /// **'{count} item'**
  String itemCountOne(int count);

  /// No description provided for @chartMovements14d.
  ///
  /// In en, this message translates to:
  /// **'Movements · last 14 days'**
  String get chartMovements14d;

  /// No description provided for @chartNoMovements.
  ///
  /// In en, this message translates to:
  /// **'No IN or OUT movements in this period.'**
  String get chartNoMovements;

  /// No description provided for @chartStockValueTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock value by category'**
  String get chartStockValueTitle;

  /// No description provided for @chartStockValueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stock value appears as items are received.'**
  String get chartStockValueEmpty;

  /// No description provided for @itemCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{category}  ·  {location}'**
  String itemCardSubtitle(String category, String location);

  /// No description provided for @itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer in storage.'**
  String get itemNotFound;

  /// No description provided for @backToStorage.
  ///
  /// In en, this message translates to:
  /// **'Back to storage'**
  String get backToStorage;

  /// No description provided for @itemLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this item.'**
  String get itemLoadError;

  /// No description provided for @itemDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get itemDetailsTitle;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current stock'**
  String get currentStock;

  /// No description provided for @reorderAt.
  ///
  /// In en, this message translates to:
  /// **'Reorder when stock reaches {min} or less'**
  String reorderAt(int min);

  /// No description provided for @addStockAtLocation.
  ///
  /// In en, this message translates to:
  /// **'Add stock at a location'**
  String get addStockAtLocation;

  /// No description provided for @stockByLocation.
  ///
  /// In en, this message translates to:
  /// **'Stock by location'**
  String get stockByLocation;

  /// No description provided for @noStockMovementsForItem.
  ///
  /// In en, this message translates to:
  /// **'No stock movements have been recorded for this item.'**
  String get noStockMovementsForItem;

  /// No description provided for @recordMovement.
  ///
  /// In en, this message translates to:
  /// **'Record movement'**
  String get recordMovement;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @adjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjust;

  /// No description provided for @movementHistory.
  ///
  /// In en, this message translates to:
  /// **'Movement history'**
  String get movementHistory;

  /// No description provided for @noMovementsForItem.
  ///
  /// In en, this message translates to:
  /// **'No movements recorded for this item yet.'**
  String get noMovementsForItem;

  /// No description provided for @barcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcodeLabel;

  /// No description provided for @itemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemLabel;

  /// No description provided for @itemLabelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a QR and barcode label for this item.'**
  String get itemLabelSubtitle;

  /// No description provided for @unitOfMeasureLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit of measure'**
  String get unitOfMeasureLabel;

  /// No description provided for @unitConversionLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit conversion'**
  String get unitConversionLabel;

  /// No description provided for @unitConversionValue.
  ///
  /// In en, this message translates to:
  /// **'1 {unit} = {factor} {baseUnit}'**
  String unitConversionValue(String unit, String factor, String baseUnit);

  /// No description provided for @currentStockValue.
  ///
  /// In en, this message translates to:
  /// **'Current stock value'**
  String get currentStockValue;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @decreaseStockAt.
  ///
  /// In en, this message translates to:
  /// **'Decrease stock at {path}'**
  String decreaseStockAt(String path);

  /// No description provided for @increaseStockAt.
  ///
  /// In en, this message translates to:
  /// **'Increase stock at {path}'**
  String increaseStockAt(String path);

  /// No description provided for @movementRef.
  ///
  /// In en, this message translates to:
  /// **'Ref: {value}'**
  String movementRef(String value);

  /// No description provided for @movementParty.
  ///
  /// In en, this message translates to:
  /// **'Party: {value}'**
  String movementParty(String value);

  /// No description provided for @movementBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch: {value}'**
  String movementBatch(String value);

  /// No description provided for @movementExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry: {date}'**
  String movementExpiry(String date);

  /// No description provided for @movementQtyMoved.
  ///
  /// In en, this message translates to:
  /// **'{quantity} moved'**
  String movementQtyMoved(int quantity);

  /// No description provided for @shareLabelPdf.
  ///
  /// In en, this message translates to:
  /// **'Share label PDF'**
  String get shareLabelPdf;

  /// No description provided for @printLabel.
  ///
  /// In en, this message translates to:
  /// **'Print label'**
  String get printLabel;

  /// No description provided for @labelActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the label action: {message}'**
  String labelActionFailed(String message);

  /// No description provided for @addStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get addStock;

  /// No description provided for @quantityToAdd.
  ///
  /// In en, this message translates to:
  /// **'Quantity to add'**
  String get quantityToAdd;

  /// No description provided for @quantityGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number greater than zero'**
  String get quantityGreaterThanZero;

  /// No description provided for @locationPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a bin location'**
  String get locationPickerTitle;

  /// No description provided for @searchLocations.
  ///
  /// In en, this message translates to:
  /// **'Search locations'**
  String get searchLocations;

  /// No description provided for @searchLocationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search any part of the location path'**
  String get searchLocationsHint;

  /// No description provided for @clearLocationSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear location search'**
  String get clearLocationSearch;

  /// No description provided for @noMatchingBins.
  ///
  /// In en, this message translates to:
  /// **'No matching bin locations.'**
  String get noMatchingBins;

  /// No description provided for @useLocation.
  ///
  /// In en, this message translates to:
  /// **'Use {path}'**
  String useLocation(String path);

  /// No description provided for @noLocationsHint.
  ///
  /// In en, this message translates to:
  /// **'Create a warehouse and its zones, aisles, shelves, and bins first.'**
  String get noLocationsHint;

  /// No description provided for @activityLogLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the activity log.'**
  String get activityLogLoadError;

  /// No description provided for @activityLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded yet.'**
  String get activityLogEmpty;

  /// No description provided for @scanItemBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan item barcode'**
  String get scanItemBarcode;

  /// No description provided for @enterBarcodeManually.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode manually'**
  String get enterBarcodeManually;

  /// No description provided for @cameraUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera is unavailable. You can enter the barcode instead.'**
  String get cameraUnavailableMessage;

  /// No description provided for @enterBarcode.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode'**
  String get enterBarcode;

  /// No description provided for @placeBarcodeInFrame.
  ///
  /// In en, this message translates to:
  /// **'Place the barcode inside the frame.'**
  String get placeBarcodeInFrame;

  /// No description provided for @barcodeOrSku.
  ///
  /// In en, this message translates to:
  /// **'Barcode or SKU'**
  String get barcodeOrSku;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @enterBarcodeOrSku.
  ///
  /// In en, this message translates to:
  /// **'Enter a barcode or SKU.'**
  String get enterBarcodeOrSku;

  /// No description provided for @userRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'User roles'**
  String get userRolesTitle;

  /// No description provided for @addLocalUser.
  ///
  /// In en, this message translates to:
  /// **'Add local user'**
  String get addLocalUser;

  /// No description provided for @localUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Local demo users all sign in with password 123. This role setup is for local testing, not production security.'**
  String get localUsersHint;

  /// No description provided for @couldNotLoadUsers.
  ///
  /// In en, this message translates to:
  /// **'Could not load users: {error}'**
  String couldNotLoadUsers(String error);

  /// No description provided for @userRoleYou.
  ///
  /// In en, this message translates to:
  /// **'{role} · You'**
  String userRoleYou(String role);

  /// No description provided for @savedUserRole.
  ///
  /// In en, this message translates to:
  /// **'Saved {username} as {role}.'**
  String savedUserRole(String username, String role);

  /// No description provided for @invalidUser.
  ///
  /// In en, this message translates to:
  /// **'Invalid user.'**
  String get invalidUser;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @saveUser.
  ///
  /// In en, this message translates to:
  /// **'Save user'**
  String get saveUser;

  /// No description provided for @warehouseLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouse locations'**
  String get warehouseLocationsTitle;

  /// No description provided for @warehouseLocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize stock through warehouses, zones, aisles, shelves, and bins.'**
  String get warehouseLocationsSubtitle;

  /// No description provided for @addWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Add warehouse'**
  String get addWarehouse;

  /// No description provided for @archivedFilter.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedFilter;

  /// No description provided for @archivedTag.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedTag;

  /// No description provided for @noWarehousesYet.
  ///
  /// In en, this message translates to:
  /// **'No warehouses yet. Add one to start building your location tree.'**
  String get noWarehousesYet;

  /// No description provided for @noActiveWarehouses.
  ///
  /// In en, this message translates to:
  /// **'No active warehouses. Add a warehouse to start.'**
  String get noActiveWarehouses;

  /// No description provided for @addLocationLevel.
  ///
  /// In en, this message translates to:
  /// **'Add {level}'**
  String addLocationLevel(String level);

  /// No description provided for @editLocationLevel.
  ///
  /// In en, this message translates to:
  /// **'Edit {level}'**
  String editLocationLevel(String level);

  /// No description provided for @archiveLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String archiveLocationTitle(String name);

  /// No description provided for @archiveLocationMessage.
  ///
  /// In en, this message translates to:
  /// **'Archived locations are hidden from the location picker. You can restore them later.'**
  String get archiveLocationMessage;

  /// No description provided for @archiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveAction;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @locationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get locationNameLabel;

  /// No description provided for @locationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a location name'**
  String get locationNameRequired;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @locationActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Location actions'**
  String get locationActionsTooltip;

  /// No description provided for @noChildLocations.
  ///
  /// In en, this message translates to:
  /// **'No child locations'**
  String get noChildLocations;

  /// No description provided for @stockMovementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock movements'**
  String get stockMovementsTitle;

  /// No description provided for @stockMovementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record every stock change and review its history.'**
  String get stockMovementsSubtitle;

  /// No description provided for @adjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get adjustmentLabel;

  /// No description provided for @suppliersCustomers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers & customers'**
  String get suppliersCustomers;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @filtersActive.
  ///
  /// In en, this message translates to:
  /// **'Filters · {filters}'**
  String filtersActive(String filters);

  /// No description provided for @filterMovementType.
  ///
  /// In en, this message translates to:
  /// **'Movement type'**
  String get filterMovementType;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get allLocations;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRange;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @historyHeading.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyHeading;

  /// No description provided for @refreshMovements.
  ///
  /// In en, this message translates to:
  /// **'Refresh movements'**
  String get refreshMovements;

  /// No description provided for @noStockMovementsYet.
  ///
  /// In en, this message translates to:
  /// **'No stock movements yet'**
  String get noStockMovementsYet;

  /// No description provided for @noMovementsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No movements match these filters'**
  String get noMovementsMatchFilters;

  /// No description provided for @noStockMovementsBody.
  ///
  /// In en, this message translates to:
  /// **'Receive, issue, transfer, or adjust stock to build your history.'**
  String get noStockMovementsBody;

  /// No description provided for @noMovementsMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try changing or clearing the filters.'**
  String get noMovementsMatchBody;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @archivedSuffix.
  ///
  /// In en, this message translates to:
  /// **' (archived)'**
  String get archivedSuffix;

  /// No description provided for @addParty.
  ///
  /// In en, this message translates to:
  /// **'Add {type}'**
  String addParty(String type);

  /// No description provided for @editParty.
  ///
  /// In en, this message translates to:
  /// **'Edit {type}'**
  String editParty(String type);

  /// No description provided for @suppliersPlural.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliersPlural;

  /// No description provided for @customersPlural.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersPlural;

  /// No description provided for @activeFilter.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeFilter;

  /// No description provided for @noArchivedParty.
  ///
  /// In en, this message translates to:
  /// **'No archived {type}s'**
  String noArchivedParty(String type);

  /// No description provided for @noPartyYet.
  ///
  /// In en, this message translates to:
  /// **'No {type}s yet'**
  String noPartyYet(String type);

  /// No description provided for @partyAddContactHint.
  ///
  /// In en, this message translates to:
  /// **'Add a contact to attach it to stock movements.'**
  String get partyAddContactHint;

  /// No description provided for @editPartyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editPartyTooltip(String name);

  /// No description provided for @restorePartyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String restorePartyTooltip(String name);

  /// No description provided for @archivePartyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}'**
  String archivePartyTooltip(String name);

  /// No description provided for @partiesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load suppliers and customers.'**
  String get partiesLoadError;

  /// No description provided for @noContactDetails.
  ///
  /// In en, this message translates to:
  /// **'No contact details'**
  String get noContactDetails;

  /// No description provided for @archivePartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String archivePartyTitle(String name);

  /// No description provided for @archivePartyMessage.
  ///
  /// In en, this message translates to:
  /// **'Past movements will keep their saved contact details.'**
  String get archivePartyMessage;

  /// No description provided for @partyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get partyName;

  /// No description provided for @partyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get partyNameRequired;

  /// No description provided for @partyPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get partyPhone;

  /// No description provided for @partyEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get partyEmail;

  /// No description provided for @partyEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get partyEmailInvalid;

  /// No description provided for @partyAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get partyAddress;

  /// No description provided for @partyNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get partyNotes;

  /// No description provided for @saveContact.
  ///
  /// In en, this message translates to:
  /// **'Save contact'**
  String get saveContact;

  /// No description provided for @stockCountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock counts'**
  String get stockCountsTitle;

  /// No description provided for @stockCountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Count a warehouse or any location. Confirming a count records adjustment movements for the differences.'**
  String get stockCountsSubtitle;

  /// No description provided for @startStockCount.
  ///
  /// In en, this message translates to:
  /// **'Start stock count'**
  String get startStockCount;

  /// No description provided for @countHistory.
  ///
  /// In en, this message translates to:
  /// **'Count history'**
  String get countHistory;

  /// No description provided for @noStockCountsYet.
  ///
  /// In en, this message translates to:
  /// **'No stock counts yet. Start a count to begin.'**
  String get noStockCountsYet;

  /// No description provided for @entireWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Entire warehouse'**
  String get entireWarehouse;

  /// No description provided for @archivedLocation.
  ///
  /// In en, this message translates to:
  /// **'Archived location'**
  String get archivedLocation;

  /// No description provided for @countProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} counted'**
  String countProgress(int completed, int total);

  /// No description provided for @itemsCounted.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} items counted'**
  String itemsCounted(int completed, int total);

  /// No description provided for @countCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get countCompleted;

  /// No description provided for @countInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get countInProgress;

  /// No description provided for @createActiveBinBeforeCounting.
  ///
  /// In en, this message translates to:
  /// **'Create an active bin location before counting.'**
  String get createActiveBinBeforeCounting;

  /// No description provided for @countScope.
  ///
  /// In en, this message translates to:
  /// **'Count scope'**
  String get countScope;

  /// No description provided for @startAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startAction;

  /// No description provided for @completedStockCount.
  ///
  /// In en, this message translates to:
  /// **'Completed stock count'**
  String get completedStockCount;

  /// No description provided for @stockCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock count'**
  String get stockCountTitle;

  /// No description provided for @addItemBin.
  ///
  /// In en, this message translates to:
  /// **'Add item / bin'**
  String get addItemBin;

  /// No description provided for @scanItem.
  ///
  /// In en, this message translates to:
  /// **'Scan item'**
  String get scanItem;

  /// No description provided for @noStockInScope.
  ///
  /// In en, this message translates to:
  /// **'No stock is currently recorded in this scope. Add an item and bin to count found stock.'**
  String get noStockInScope;

  /// No description provided for @saveProgress.
  ///
  /// In en, this message translates to:
  /// **'Save progress'**
  String get saveProgress;

  /// No description provided for @confirmCount.
  ///
  /// In en, this message translates to:
  /// **'Confirm count'**
  String get confirmCount;

  /// No description provided for @systemQuantity.
  ///
  /// In en, this message translates to:
  /// **'System quantity: {quantity}'**
  String systemQuantity(int quantity);

  /// No description provided for @countedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Counted quantity'**
  String get countedQuantity;

  /// No description provided for @enterPhysicalCount.
  ///
  /// In en, this message translates to:
  /// **'Enter the physical count'**
  String get enterPhysicalCount;

  /// No description provided for @notCountedYet.
  ///
  /// In en, this message translates to:
  /// **'Not counted yet'**
  String get notCountedYet;

  /// No description provided for @differenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Difference: {value}'**
  String differenceLabel(String value);

  /// No description provided for @addActiveItemAndBin.
  ///
  /// In en, this message translates to:
  /// **'Add an active item and bin before counting.'**
  String get addActiveItemAndBin;

  /// No description provided for @noActiveItemMatchesBarcode.
  ///
  /// In en, this message translates to:
  /// **'No active item matches that barcode.'**
  String get noActiveItemMatchesBarcode;

  /// No description provided for @stockCountProgressSaved.
  ///
  /// In en, this message translates to:
  /// **'Stock count progress saved.'**
  String get stockCountProgressSaved;

  /// No description provided for @enterCountedQuantityForAll.
  ///
  /// In en, this message translates to:
  /// **'Enter a counted quantity for every item first.'**
  String get enterCountedQuantityForAll;

  /// No description provided for @confirmStockCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm stock count?'**
  String get confirmStockCountTitle;

  /// No description provided for @confirmStockCountMessage.
  ///
  /// In en, this message translates to:
  /// **'Differences will be recorded as count-correction movements. This action cannot be undone.'**
  String get confirmStockCountMessage;

  /// No description provided for @keepCounting.
  ///
  /// In en, this message translates to:
  /// **'Keep counting'**
  String get keepCounting;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @enterWholeZeroOrGreater.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number zero or greater.'**
  String get enterWholeZeroOrGreater;

  /// No description provided for @addItemToCount.
  ///
  /// In en, this message translates to:
  /// **'Add item to count'**
  String get addItemToCount;

  /// No description provided for @binLabel.
  ///
  /// In en, this message translates to:
  /// **'Bin'**
  String get binLabel;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @chooseScannedItemBin.
  ///
  /// In en, this message translates to:
  /// **'Choose the scanned item bin'**
  String get chooseScannedItemBin;

  /// No description provided for @recordStockMovement.
  ///
  /// In en, this message translates to:
  /// **'Record stock movement'**
  String get recordStockMovement;

  /// No description provided for @addActiveItemBeforeRecording.
  ///
  /// In en, this message translates to:
  /// **'Add an active item before recording stock.'**
  String get addActiveItemBeforeRecording;

  /// No description provided for @createActiveBinBeforeRecording.
  ///
  /// In en, this message translates to:
  /// **'Create an active bin location before recording stock.'**
  String get createActiveBinBeforeRecording;

  /// No description provided for @chooseItem.
  ///
  /// In en, this message translates to:
  /// **'Choose an item.'**
  String get chooseItem;

  /// No description provided for @adjustmentDirection.
  ///
  /// In en, this message translates to:
  /// **'Adjustment direction'**
  String get adjustmentDirection;

  /// No description provided for @removeStock.
  ///
  /// In en, this message translates to:
  /// **'Remove stock'**
  String get removeStock;

  /// No description provided for @fromLocation.
  ///
  /// In en, this message translates to:
  /// **'From location'**
  String get fromLocation;

  /// No description provided for @toLocation.
  ///
  /// In en, this message translates to:
  /// **'To location'**
  String get toLocation;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @quantityGreaterThanZeroError.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity greater than zero.'**
  String get quantityGreaterThanZeroError;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @chooseReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason.'**
  String get chooseReason;

  /// No description provided for @enterReason.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason.'**
  String get enterReason;

  /// No description provided for @referenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference number (optional)'**
  String get referenceOptional;

  /// No description provided for @batchLotOptional.
  ///
  /// In en, this message translates to:
  /// **'Batch / lot number (optional)'**
  String get batchLotOptional;

  /// No description provided for @addExpiryDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Add expiry date (optional)'**
  String get addExpiryDateOptional;

  /// No description provided for @expiryDateValue.
  ///
  /// In en, this message translates to:
  /// **'Expiry date: {date}'**
  String expiryDateValue(String date);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingLabel;

  /// No description provided for @saveMovement.
  ///
  /// In en, this message translates to:
  /// **'Save movement'**
  String get saveMovement;

  /// No description provided for @chooseField.
  ///
  /// In en, this message translates to:
  /// **'Choose a {label}.'**
  String chooseField(String label);

  /// No description provided for @partyTypeOptional.
  ///
  /// In en, this message translates to:
  /// **'{type} (optional)'**
  String partyTypeOptional(String type);

  /// No description provided for @addContactsFromMovements.
  ///
  /// In en, this message translates to:
  /// **'Add contacts from the Movements tab.'**
  String get addContactsFromMovements;

  /// No description provided for @noneOption.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneOption;

  /// No description provided for @noStockBatchesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No stock batches are available in the selected location.'**
  String get noStockBatchesAvailable;

  /// No description provided for @batchToUse.
  ///
  /// In en, this message translates to:
  /// **'Batch to use'**
  String get batchToUse;

  /// No description provided for @batchSuggestionHelper.
  ///
  /// In en, this message translates to:
  /// **'Suggested in FEFO order, then FIFO.'**
  String get batchSuggestionHelper;

  /// No description provided for @noExpiry.
  ///
  /// In en, this message translates to:
  /// **'no expiry'**
  String get noExpiry;

  /// No description provided for @expiryShort.
  ///
  /// In en, this message translates to:
  /// **'exp {date}'**
  String expiryShort(String date);

  /// No description provided for @batchOptionLabel.
  ///
  /// In en, this message translates to:
  /// **'{batch} · {quantity} · {expiry}'**
  String batchOptionLabel(String batch, int quantity, String expiry);

  /// No description provided for @checkMovementDetails.
  ///
  /// In en, this message translates to:
  /// **'Check the movement details.'**
  String get checkMovementDetails;

  /// No description provided for @adjustDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get adjustDamaged;

  /// No description provided for @adjustExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get adjustExpired;

  /// No description provided for @adjustLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get adjustLost;

  /// No description provided for @adjustFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get adjustFound;

  /// No description provided for @adjustCountCorrection.
  ///
  /// In en, this message translates to:
  /// **'Count correction'**
  String get adjustCountCorrection;

  /// No description provided for @colCostPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Cost per unit'**
  String get colCostPerUnit;

  /// No description provided for @colStockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get colStockValue;

  /// No description provided for @colItemCount.
  ///
  /// In en, this message translates to:
  /// **'Item count'**
  String get colItemCount;

  /// No description provided for @colTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total units'**
  String get colTotalUnits;

  /// No description provided for @colType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @colReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get colReference;

  /// No description provided for @colCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get colCreatedBy;

  /// No description provided for @colLastOut.
  ///
  /// In en, this message translates to:
  /// **'Last OUT'**
  String get colLastOut;

  /// No description provided for @colDaysSinceOut.
  ///
  /// In en, this message translates to:
  /// **'Days since OUT'**
  String get colDaysSinceOut;

  /// No description provided for @colReorderLevel.
  ///
  /// In en, this message translates to:
  /// **'Reorder level'**
  String get colReorderLevel;

  /// No description provided for @colShortage.
  ///
  /// In en, this message translates to:
  /// **'Shortage'**
  String get colShortage;

  /// No description provided for @colLocations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get colLocations;

  /// No description provided for @colBatchLot.
  ///
  /// In en, this message translates to:
  /// **'Batch / lot'**
  String get colBatchLot;

  /// No description provided for @colExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get colExpiryDate;

  /// No description provided for @colDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'Days remaining'**
  String get colDaysRemaining;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
