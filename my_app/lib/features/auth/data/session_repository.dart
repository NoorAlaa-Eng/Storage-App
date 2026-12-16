import 'dart:io';

import 'package:hive_ce/hive.dart';

import '../models/app_user.dart';

abstract interface class SessionRepository {
  Future<AppUser?> getCurrentUser();

  Future<void> saveCurrentUser(AppUser user);

  Future<void> clearSession();
}

class HiveSessionRepository implements SessionRepository {
  HiveSessionRepository(this._box);

  static const _usernameKey = 'username';
  static const _roleKey = 'role';

  final Box<String> _box;

  @override
  Future<AppUser?> getCurrentUser() async {
    final username = _box.get(_usernameKey);
    if (username == null) return null;
    final roleName = _box.get(_roleKey);
    final role = UserRole.values.firstWhere(
      (value) => value.name == roleName,
      orElse: () => UserRole.admin,
    );
    return AppUser(username: username, role: role);
  }

  @override
  Future<void> saveCurrentUser(AppUser user) {
    return _withSessionErrors(() async {
      await _box.put(_usernameKey, user.username);
      await _box.put(_roleKey, user.role.name);
    });
  }

  @override
  Future<void> clearSession() {
    return _withSessionErrors(() async {
      await _box.delete(_usernameKey);
      await _box.delete(_roleKey);
    });
  }

  Future<void> _withSessionErrors(Future<void> Function() action) async {
    try {
      await action();
    } on HiveError catch (error) {
      throw SessionPersistenceException(
        'Could not save your login session locally.',
        error,
      );
    } on FileSystemException catch (error) {
      throw SessionPersistenceException(
        'Could not access your saved login session.',
        error,
      );
    }
  }
}

class SessionPersistenceException implements Exception {
  const SessionPersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => message;
}
