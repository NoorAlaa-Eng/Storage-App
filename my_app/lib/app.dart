import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/data/sync_repository.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/data/session_repository.dart';
import 'features/auth/data/user_role_repository.dart';
import 'features/auth/login_page.dart';
import 'features/auth/state/session_controller.dart';
import 'features/storage/data/party_repository.dart';
import 'features/storage/data/activity_log_repository.dart';
import 'features/storage/data/storage_repository.dart';
import 'features/storage/state/party_controller.dart';
import 'features/storage/state/storage_controller.dart';
import 'features/storage/services/local_alert_service.dart';
import 'features/storage/ui/pages/storage_home_page.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/models/app_settings.dart';
import 'features/settings/state/settings_controller.dart';
import 'l10n/l10n.dart';

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.storageRepository,
    required this.sessionRepository,
    this.partyRepository,
    this.userRoleRepository,
    this.activityLogRepository,
    this.localAlertService,
    this.syncRepository,
    this.settingsRepository,
    this.authService = const DemoAuthService(),
  });

  final StorageRepository storageRepository;
  final SessionRepository sessionRepository;
  final PartyRepository? partyRepository;
  final UserRoleRepository? userRoleRepository;
  final ActivityLogRepository? activityLogRepository;
  final LocalAlertService? localAlertService;
  final SyncRepository? syncRepository;
  final SettingsRepository? settingsRepository;
  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        storageRepositoryProvider.overrideWithValue(storageRepository),
        partyRepositoryProvider.overrideWithValue(
          partyRepository ?? InMemoryPartyRepository(),
        ),
        localAlertServiceProvider.overrideWithValue(
          localAlertService ?? LocalAlertService.disabled(),
        ),
        sessionRepositoryProvider.overrideWithValue(sessionRepository),
        currentActorProvider.overrideWith(
          (ref) =>
              ref.watch(sessionControllerProvider).asData?.value?.username ??
              'Local user',
        ),
        userRoleRepositoryProvider.overrideWithValue(
          userRoleRepository ?? InMemoryUserRoleRepository(),
        ),
        activityLogRepositoryProvider.overrideWithValue(
          activityLogRepository ?? InMemoryActivityLogRepository(),
        ),
        syncRepositoryProvider.overrideWithValue(
          syncRepository ?? const DisabledSyncRepository(),
        ),
        settingsRepositoryProvider.overrideWithValue(
          settingsRepository ?? InMemorySettingsRepository(),
        ),
      ],
      child: _AppRoot(authService: authService),
    );
  }
}

class _AppRoot extends ConsumerWidget {
  const _AppRoot({required this.authService});

  final AuthService authService;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(settingsControllerProvider).asData?.value ??
        AppSettings.defaults;
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.language.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppSessionGate(authService: authService),
    );
  }
}

class AppSessionGate extends ConsumerWidget {
  const AppSessionGate({super.key, required this.authService});

  final AuthService authService;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(sessionControllerProvider)
        .when(
          data: (user) => user == null
              ? LoginPage(authService: authService)
              : const StorageHomePage(),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (error, stackTrace) => Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.sessionLoadError,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () =>
                          ref.invalidate(sessionControllerProvider),
                      child: Text(context.l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}
