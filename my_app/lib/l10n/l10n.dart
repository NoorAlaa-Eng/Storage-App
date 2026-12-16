import 'package:flutter/widgets.dart';

import '../features/auth/models/app_user.dart';
import '../features/storage/models/stock_movement.dart';
import '../features/storage/models/storage_item.dart';
import '../features/storage/models/storage_location.dart';
import '../features/storage/models/storage_party.dart';
import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}

String localizedUnit(AppLocalizations l10n, UnitOfMeasure unit) =>
    switch (unit) {
      UnitOfMeasure.piece => l10n.unitPiece,
      UnitOfMeasure.box => l10n.unitBox,
      UnitOfMeasure.carton => l10n.unitCarton,
      UnitOfMeasure.pallet => l10n.unitPallet,
      UnitOfMeasure.kilogram => l10n.unitKilogram,
      UnitOfMeasure.liter => l10n.unitLiter,
    };

String localizedMovementType(AppLocalizations l10n, StockMovementType type) =>
    switch (type) {
      StockMovementType.openingBalance => l10n.movementOpeningBalance,
      StockMovementType.inStock => l10n.movementIn,
      StockMovementType.outStock => l10n.movementOut,
      StockMovementType.transfer => l10n.movementTransfer,
      StockMovementType.adjustment => l10n.movementAdjustment,
    };

String localizedLocationLevel(AppLocalizations l10n, LocationLevel level) =>
    switch (level) {
      LocationLevel.warehouse => l10n.levelWarehouse,
      LocationLevel.zone => l10n.levelZone,
      LocationLevel.aisle => l10n.levelAisle,
      LocationLevel.shelf => l10n.levelShelf,
      LocationLevel.bin => l10n.levelBin,
    };

String localizedRole(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.admin => l10n.roleAdmin,
  UserRole.manager => l10n.roleManager,
  UserRole.storekeeper => l10n.roleStorekeeper,
  UserRole.viewer => l10n.roleViewer,
};

String localizedPartyType(AppLocalizations l10n, StoragePartyType type) =>
    switch (type) {
      StoragePartyType.supplier => l10n.partySupplier,
      StoragePartyType.customer => l10n.partyCustomer,
    };

String localizedCategory(AppLocalizations l10n, String category) =>
    switch (category) {
      'General' => l10n.categoryGeneral,
      'Electronics' => l10n.categoryElectronics,
      'Furniture' => l10n.categoryFurniture,
      'Tools' => l10n.categoryTools,
      'Clothing' => l10n.categoryClothing,
      'Documents' => l10n.categoryDocuments,
      'Other' => l10n.categoryOther,
      'All' => l10n.categoryAll,
      _ => category,
    };
