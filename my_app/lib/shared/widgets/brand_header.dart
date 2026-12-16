import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../features/auth/models/app_user.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.role,
    required this.onLogout,
    required this.onOpenActivity,
    this.onAdd,
    this.onManageUsers,
  });

  final UserRole role;
  final VoidCallback? onAdd;
  final VoidCallback onLogout;
  final VoidCallback onOpenActivity;
  final VoidCallback? onManageUsers;

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.only(right: 6),
          child: Chip(
            backgroundColor: colors.surfaceContainerHigh,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
            label: Text(
              role.label,
              style: textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        if (onAdd != null)
          IconButton(
            tooltip: 'Add item',
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle_outline),
            color: colors.primary,
          ),
        PopupMenuButton<String>(
          tooltip: 'Account menu',
          onSelected: (value) {
            switch (value) {
              case 'activity':
                onOpenActivity();
              case 'users':
                onManageUsers?.call();
              case 'logout':
                onLogout();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'activity',
              child: const Row(
                children: [
                  Icon(Icons.history),
                  SizedBox(width: 10),
                  Text('Activity log'),
                ],
              ),
            ),
            if (onManageUsers != null)
              const PopupMenuItem(
                value: 'users',
                child: Row(
                  children: [
                    Icon(Icons.manage_accounts_outlined),
                    SizedBox(width: 10),
                    Text('Manage users'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout),
                  SizedBox(width: 10),
                  Text('Log out'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
