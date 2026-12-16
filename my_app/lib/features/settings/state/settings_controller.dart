import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/models/storage_item.dart';
import '../data/settings_repository.dart';
import '../models/app_settings.dart';

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() {
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    await _update((settings) => settings.copyWith(themeMode: themeMode));
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _update((settings) => settings.copyWith(language: language));
  }

  Future<void> setLowStockThreshold(int days) async {
    if (days < 1) throw ArgumentError.value(days, 'days');
    await _update((settings) => settings.copyWith(lowStockThreshold: days));
  }

  Future<void> setExpiryWarningDays(int days) async {
    if (days < 1) throw ArgumentError.value(days, 'days');
    await _update((settings) => settings.copyWith(expiryWarningDays: days));
  }

  Future<void> setDefaultUnit(UnitOfMeasure unit) async {
    await _update((settings) => settings.copyWith(defaultUnit: unit));
  }

  Future<void> _update(AppSettings Function(AppSettings current) update) async {
    final current = state.asData?.value ?? await future;
    final updated = update(current);
    await ref.read(settingsRepositoryProvider).save(updated);
    state = AsyncData(updated);
  }
}
