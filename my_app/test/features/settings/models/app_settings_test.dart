import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/features/settings/models/app_settings.dart';
import 'package:my_app/features/storage/models/storage_item.dart';

void main() {
  test('settings JSON round-trip preserves preferences', () {
    const settings = AppSettings(
      themeMode: ThemeMode.dark,
      language: AppLanguage.arabic,
      lowStockThreshold: 12,
      expiryWarningDays: 60,
      defaultUnit: UnitOfMeasure.carton,
    );

    final decoded = AppSettings.fromJson(settings.toJson());

    expect(decoded.themeMode, ThemeMode.dark);
    expect(decoded.language, AppLanguage.arabic);
    expect(decoded.lowStockThreshold, 12);
    expect(decoded.expiryWarningDays, 60);
    expect(decoded.defaultUnit, UnitOfMeasure.carton);
  });

  test('invalid saved settings fall back to safe defaults', () {
    final decoded = AppSettings.fromJson({
      'themeMode': 'unknown',
      'language': 'unknown',
      'lowStockThreshold': -1,
      'expiryWarningDays': 0,
      'defaultUnit': 'unknown',
    });

    expect(decoded.themeMode, ThemeMode.system);
    expect(decoded.language, AppLanguage.system);
    expect(decoded.lowStockThreshold, AppSettings.defaults.lowStockThreshold);
    expect(decoded.expiryWarningDays, AppSettings.defaults.expiryWarningDays);
    expect(decoded.defaultUnit, UnitOfMeasure.piece);
  });
}
