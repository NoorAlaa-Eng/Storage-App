import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:my_app/features/settings/data/settings_repository.dart';
import 'package:my_app/features/settings/models/app_settings.dart';
import 'package:my_app/features/storage/models/storage_item.dart';

void main() {
  test('Hive settings repository persists app preferences', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-settings-test-',
    );
    try {
      Hive.init(directory.path);
      var box = await Hive.openBox<String>('test_settings');
      var repository = HiveSettingsRepository(box);
      expect((await repository.load()).language, AppLanguage.system);

      const settings = AppSettings(
        themeMode: ThemeMode.light,
        language: AppLanguage.english,
        lowStockThreshold: 8,
        expiryWarningDays: 14,
        defaultUnit: UnitOfMeasure.box,
      );
      await repository.save(settings);
      await box.close();

      box = await Hive.openBox<String>('test_settings');
      repository = HiveSettingsRepository(box);
      final restored = await repository.load();
      expect(restored.themeMode, ThemeMode.light);
      expect(restored.language, AppLanguage.english);
      expect(restored.lowStockThreshold, 8);
      expect(restored.expiryWarningDays, 14);
      expect(restored.defaultUnit, UnitOfMeasure.box);
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
}
