import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../l10n/l10n.dart';
import '../../storage/models/storage_item.dart';
import '../data/settings_repository.dart';
import '../models/app_settings.dart';
import '../state/settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final settings =
        ref.watch(settingsControllerProvider).asData?.value ??
        AppSettings.defaults;
    final controller = ref.read(settingsControllerProvider.notifier);

    Future<void> update(Future<void> Function() action) async {
      try {
        await action();
      } on SettingsPersistenceException catch (error) {
        if (!context.mounted) return;
        _showMessage(context, error.message);
        return;
      }
      if (!context.mounted) return;
      _showMessage(context, l10n.settingsSaved);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              key: const Key('settings-list'),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Text(l10n.settingsSubtitle, style: textTheme.bodyLarge),
                const SizedBox(height: 20),
                _SettingsSection(
                  title: l10n.settingsAppearance,
                  icon: Icons.palette_outlined,
                  children: [
                    DropdownButtonFormField<ThemeMode>(
                      key: const Key('settings-theme'),
                      isExpanded: true,
                      initialValue: settings.themeMode,
                      decoration: InputDecoration(
                        labelText: l10n.settingsTheme,
                        prefixIcon: const Icon(Icons.contrast_outlined),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(l10n.themeSystem),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(l10n.themeLight),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(l10n.themeDark),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          update(() => controller.setThemeMode(value));
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<AppLanguage>(
                      key: const Key('settings-language'),
                      isExpanded: true,
                      initialValue: settings.language,
                      decoration: InputDecoration(
                        labelText: l10n.settingsLanguage,
                        prefixIcon: const Icon(Icons.language_outlined),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: AppLanguage.system,
                          child: Text(l10n.languageSystem),
                        ),
                        DropdownMenuItem(
                          value: AppLanguage.english,
                          child: Text(l10n.languageEnglish),
                        ),
                        DropdownMenuItem(
                          value: AppLanguage.arabic,
                          child: Text(l10n.languageArabic),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          update(() => controller.setLanguage(value));
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: l10n.settingsDefaults,
                  icon: Icons.tune_outlined,
                  children: [
                    DropdownButtonFormField<int>(
                      key: const Key('settings-low-stock'),
                      isExpanded: true,
                      initialValue: _optionValue(
                        settings.lowStockThreshold,
                        const [1, 2, 3, 5, 10, 20],
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.settingsLowStock,
                        helperText: l10n.settingsLowStockHint,
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                      ),
                      items: const [1, 2, 3, 5, 10, 20]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text('$value'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          update(() => controller.setLowStockThreshold(value));
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      key: const Key('settings-expiry-window'),
                      isExpanded: true,
                      initialValue: _optionValue(
                        settings.expiryWarningDays,
                        const [7, 14, 30, 60, 90],
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.settingsExpiryWindow,
                        helperText: l10n.settingsExpiryWindowHint,
                        prefixIcon: const Icon(Icons.event_outlined),
                      ),
                      items: [7, 14, 30, 60, 90]
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(l10n.daysCount(value)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          update(() => controller.setExpiryWarningDays(value));
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<UnitOfMeasure>(
                      key: const Key('settings-default-unit'),
                      isExpanded: true,
                      initialValue: settings.defaultUnit,
                      decoration: InputDecoration(
                        labelText: l10n.settingsDefaultUnit,
                        prefixIcon: const Icon(Icons.straighten_outlined),
                      ),
                      items: [
                        for (final unit in UnitOfMeasure.values)
                          DropdownMenuItem(
                            value: unit,
                            child: Text(localizedUnit(l10n, unit)),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          update(() => controller.setDefaultUnit(value));
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.demoHint(AppConstants.demoPassword),
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static int _optionValue(int value, List<int> options) =>
      options.contains(value) ? value : options.first;

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: colors.onPrimaryContainer),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
