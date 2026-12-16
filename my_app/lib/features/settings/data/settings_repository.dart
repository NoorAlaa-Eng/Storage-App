import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../models/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => InMemorySettingsRepository(),
);

abstract interface class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}

class HiveSettingsRepository implements SettingsRepository {
  const HiveSettingsRepository(this._box);

  static const _settingsKey = 'settings';

  final Box<String> _box;

  @override
  Future<AppSettings> load() async {
    try {
      final value = _box.get(_settingsKey);
      if (value == null) return AppSettings.defaults;
      return AppSettings.fromJson(jsonDecode(value) as Map<String, Object?>);
    } on FormatException {
      return AppSettings.defaults;
    } on HiveError catch (error) {
      throw SettingsPersistenceException('Could not load app settings.', error);
    } on FileSystemException catch (error) {
      throw SettingsPersistenceException('Could not open app settings.', error);
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    try {
      await _box.put(_settingsKey, jsonEncode(settings.toJson()));
    } on HiveError catch (error) {
      throw SettingsPersistenceException('Could not save app settings.', error);
    } on FileSystemException catch (error) {
      throw SettingsPersistenceException('Could not save app settings.', error);
    }
  }
}

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._settings = AppSettings.defaults]);

  AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async {
    _settings = settings;
  }
}

class SettingsPersistenceException implements Exception {
  const SettingsPersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => message;
}
