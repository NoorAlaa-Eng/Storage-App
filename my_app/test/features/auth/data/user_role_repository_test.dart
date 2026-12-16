import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:my_app/features/auth/data/user_role_repository.dart';
import 'package:my_app/features/auth/models/app_user.dart';

void main() {
  test('Hive role repository saves and restores assigned roles', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-user-role-test-',
    );
    try {
      Hive.init(directory.path);
      final box = await Hive.openBox<String>('test_user_roles');
      final repository = HiveUserRoleRepository(box);

      await repository.setRole('Nour', UserRole.storekeeper);

      expect(await repository.roleFor('nour'), UserRole.storekeeper);
      expect(
        (await repository.getUsers()).single,
        isA<AppUser>()
            .having((user) => user.username, 'username', 'Nour')
            .having((user) => user.role, 'role', UserRole.storekeeper),
      );
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });

  test('roles expose the intended permissions', () {
    expect(UserRole.admin.canManageUsers, isTrue);
    expect(UserRole.manager.canManageUsers, isFalse);
    expect(UserRole.manager.canManageInventory, isTrue);
    expect(UserRole.storekeeper.canRecordMovements, isTrue);
    expect(UserRole.storekeeper.canManageInventory, isFalse);
    expect(UserRole.viewer.canRecordMovements, isFalse);
    expect(UserRole.viewer.canManageCounts, isFalse);
  });
}
