import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../features/auth/models/app_user.dart';
import '../../l10n/l10n.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.role,
    required this.onLogout,
    required this.onOpenActivity,
    this.onAdd,
    this.onManageUsers,
    this.onOpenSettings,
  });

  final UserRole role;
  final VoidCallback? onAdd;
  final VoidCallback onLogout;
  final VoidCallback onOpenActivity;
  final VoidCallback? onManageUsers;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.inventory_2_outlined,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppConstants.appName.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: colors.primary,
              letterSpacing: 1.5,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: Chip(
            backgroundColor: colors.surfaceContainerHigh,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
            label: Text(
              localizedRole(l10n, role),
              style: textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        if (onAdd != null)
          IconButton(
            tooltip: l10n.addItemTooltip,
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle_outline),
            color: colors.primary,
          ),
        PopupMenuButton<String>(
          tooltip: l10n.accountMenu,
          onSelected: (value) {
            switch (value) {
              case 'activity':
                onOpenActivity();
              case 'users':
                onManageUsers?.call();
              case 'settings':
                onOpenSettings?.call();
              case 'logout':
                onLogout();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'activity',
              child: Row(
                children: [
                  const Icon(Icons.history),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.activityLog,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (onManageUsers != null)
              PopupMenuItem(
                value: 'users',
                child: Row(
                  children: [
                    const Icon(Icons.manage_accounts_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.manageUsers,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            if (onOpenSettings != null)
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    const Icon(Icons.settings_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.settingsTitle,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  const Icon(Icons.logout),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.logOut, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
