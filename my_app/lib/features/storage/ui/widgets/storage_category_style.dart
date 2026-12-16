import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class StorageCategoryStyle {
  const StorageCategoryStyle({
    required this.icon,
    required this.accentColor,
    required this.softColor,
  });

  final IconData icon;
  final Color accentColor;
  final Color softColor;

  factory StorageCategoryStyle.forCategory(
    String category,
    ColorScheme colors,
  ) {
    final (icon, accent) = switch (category) {
      'All' => (Icons.grid_view_rounded, colors.primary),
      'Electronics' => (Icons.devices_outlined, AppColors.electronicsAccent),
      'Furniture' => (Icons.chair_outlined, AppColors.furnitureAccent),
      'Tools' => (Icons.handyman_outlined, AppColors.toolsAccent),
      'Clothing' => (Icons.checkroom_outlined, AppColors.clothingAccent),
      'Documents' => (Icons.description_outlined, AppColors.documentsAccent),
      'Other' => (Icons.category_outlined, AppColors.otherAccent),
      _ => (Icons.inventory_2_outlined, colors.primary),
    };

    return StorageCategoryStyle(
      icon: icon,
      accentColor: accent,
      softColor: accent.withValues(alpha: 0.14),
    );
  }
}
