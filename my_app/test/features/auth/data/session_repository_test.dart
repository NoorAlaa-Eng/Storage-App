import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:my_app/features/auth/data/session_repository.dart';
import 'package:my_app/features/auth/models/app_user.dart';

void main() {
  test('Hive session repository restores and clears the user role', () async {
    final directory = await Directory.systemTemp.createTemp(
      'storehouse-session-test-',
    );
    try {
      Hive.init(directory.path);
      var box = await Hive.openBox<String>('test_session');
      var repository = HiveSessionRepository(box);
      const user = AppUser(username: 'nour', role: UserRole.storekeeper);
      await repository.saveCurrentUser(user);
      await box.close();

      box = await Hive.openBox<String>('test_session');
      repository = HiveSessionRepository(box);
      final restored = await repository.getCurrentUser();
      expect(restored?.username, user.username);
      expect(restored?.role, user.role);

      await repository.clearSession();
      expect(await repository.getCurrentUser(), isNull);
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
}
