import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/core/theme/app_colors.dart';
import 'package:my_app/core/theme/app_theme.dart';

void main() {
  test('light and dark themes use the restrained Storehouse palette', () {
    expect(AppColors.brandGreen, const Color(0xFF315D4B));
    expect(AppTheme.light.colorScheme.primary, AppColors.brandGreen);
    expect(AppTheme.light.colorScheme.secondary, AppColors.secondary);
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.colorScheme.surface, AppColors.darkCanvas);
    expect(AppTheme.dark.colorScheme.primary, isNot(const Color(0xFF45F02F)));
  });
}
