import 'package:flutter/material.dart';

import '../../storage/models/storage_item.dart';

enum AppLanguage { system, english, arabic }

extension AppLanguageLocale on AppLanguage {
  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.english => const Locale('en'),
    AppLanguage.arabic => const Locale('ar'),
  };

  static AppLanguage fromName(String? value) {
    return AppLanguage.values.firstWhere(
      (language) => language.name == value,
      orElse: () => AppLanguage.system,
    );
  }
}

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.system,
    this.lowStockThreshold = 5,
    this.expiryWarningDays = 30,
    this.defaultUnit = UnitOfMeasure.piece,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
  final int lowStockThreshold;
  final int expiryWarningDays;
  final UnitOfMeasure defaultUnit;

  static const defaults = AppSettings();

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    int? lowStockThreshold,
    int? expiryWarningDays,
    UnitOfMeasure? defaultUnit,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      expiryWarningDays: expiryWarningDays ?? this.expiryWarningDays,
      defaultUnit: defaultUnit ?? this.defaultUnit,
    );
  }

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'language': language.name,
    'lowStockThreshold': lowStockThreshold,
    'expiryWarningDays': expiryWarningDays,
    'defaultUnit': defaultUnit.name,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final themeModeName = json['themeMode'] as String?;
    final unitName = json['defaultUnit'] as String?;
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == themeModeName,
        orElse: () => ThemeMode.system,
      ),
      language: AppLanguageLocale.fromName(json['language'] as String?),
      lowStockThreshold: _positiveInt(
        json['lowStockThreshold'],
        defaults.lowStockThreshold,
      ),
      expiryWarningDays: _positiveInt(
        json['expiryWarningDays'],
        defaults.expiryWarningDays,
      ),
      defaultUnit: UnitOfMeasure.values.firstWhere(
        (unit) => unit.name == unitName,
        orElse: () => UnitOfMeasure.piece,
      ),
    );
  }

  static int _positiveInt(Object? value, int fallback) {
    final number = (value as num?)?.toInt();
    return number != null && number > 0 ? number : fallback;
  }
}
