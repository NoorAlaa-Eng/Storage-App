import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'features/auth/data/session_repository.dart';
import 'features/auth/data/user_role_repository.dart';
import 'features/auth/auth_service.dart';
import 'features/storage/data/party_repository.dart';
import 'features/storage/data/storage_repository.dart';
import 'features/storage/data/activity_log_repository.dart';
import 'features/storage/services/local_alert_service.dart';
import 'features/settings/data/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final applicationDirectory = await getApplicationSupportDirectory();
  Hive.init(applicationDirectory.path);
  final itemsBox = await Hive.openBox<String>(AppConstants.storageBoxName);
  final sessionBox = await Hive.openBox<String>(AppConstants.sessionBoxName);
  final movementsBox = await Hive.openBox<String>(
    AppConstants.stockMovementsBoxName,
  );
  final locationsBox = await Hive.openBox<String>(
    AppConstants.storageLocationsBoxName,
  );
  final stockCountSessionsBox = await Hive.openBox<String>(
    AppConstants.stockCountSessionsBoxName,
  );
  final partiesBox = await Hive.openBox<String>(
    AppConstants.storagePartiesBoxName,
  );
  final userRolesBox = await Hive.openBox<String>(
    AppConstants.userRolesBoxName,
  );
  final activityLogBox = await Hive.openBox<String>(
    AppConstants.activityLogBoxName,
  );
  final settingsBox = await Hive.openBox<String>(AppConstants.settingsBoxName);
  final userRoleRepository = HiveUserRoleRepository(userRolesBox);
  final localAlertService = LocalAlertService();
  await localAlertService.initialize();

  runApp(
    MyApp(
      storageRepository: HiveStorageRepository(
        itemsBox,
        movementsBox,
        locationsBox,
        stockCountSessionsBox,
      ),
      userRoleRepository: userRoleRepository,
      authService: LocalAuthService(userRoleRepository),
      activityLogRepository: HiveActivityLogRepository(activityLogBox),
      partyRepository: HivePartyRepository(partiesBox),
      localAlertService: localAlertService,
      sessionRepository: HiveSessionRepository(sessionBox),
      settingsRepository: HiveSettingsRepository(settingsBox),
    ),
  );
}
