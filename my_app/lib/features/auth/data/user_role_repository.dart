import 'dart:convert';
import 'dart:io';

import 'package:hive_ce/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';

final userRoleRepositoryProvider = Provider<UserRoleRepository>(
  (ref) => InMemoryUserRoleRepository(),
);

abstract interface class UserRoleRepository {
  Future<UserRole> roleFor(String username);

  Future<List<AppUser>> getUsers();

  Future<void> setRole(String username, UserRole role);
}

class HiveUserRoleRepository implements UserRoleRepository {
  const HiveUserRoleRepository(this._box);

  final Box<String> _box;

  @override
  Future<UserRole> roleFor(String username) async {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) throw ArgumentError.value(username, 'username');
    final json = _box.get(normalized);
    if (json == null) {
      await setRole(username, UserRole.admin);
      return UserRole.admin;
    }
    return _decodeUser(json).role;
  }

  @override
  Future<List<AppUser>> getUsers() async {
    try {
      return _box.values.map(_decodeUser).toList()..sort(
        (left, right) =>
            left.username.toLowerCase().compareTo(right.username.toLowerCase()),
      );
    } on HiveError catch (error) {
      throw UserRolePersistenceException('Could not load local users.', error);
    } on FileSystemException catch (error) {
      throw UserRolePersistenceException(
        'Could not access local users.',
        error,
      );
    }
  }

  @override
  Future<void> setRole(String username, UserRole role) async {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) throw ArgumentError.value(username, 'username');
    try {
      await _box.put(
        normalized,
        jsonEncode({'username': username.trim(), 'role': role.name}),
      );
    } on HiveError catch (error) {
      throw UserRolePersistenceException(
        'Could not save this user role.',
        error,
      );
    } on FileSystemException catch (error) {
      throw UserRolePersistenceException(
        'Could not access local users.',
        error,
      );
    }
  }

  AppUser _decodeUser(String value) {
    final json = jsonDecode(value) as Map<String, Object?>;
    return AppUser(
      username: json['username'] as String,
      role: UserRole.values.firstWhere(
        (role) => role.name == json['role'],
        orElse: () => UserRole.admin,
      ),
    );
  }
}

class InMemoryUserRoleRepository implements UserRoleRepository {
  final Map<String, AppUser> _users = {};

  @override
  Future<UserRole> roleFor(String username) async {
    final key = username.trim().toLowerCase();
    return (_users[key] ?? AppUser(username: username, role: UserRole.admin))
        .role;
  }

  @override
  Future<List<AppUser>> getUsers() async => _users.values.toList()
    ..sort(
      (left, right) =>
          left.username.toLowerCase().compareTo(right.username.toLowerCase()),
    );

  @override
  Future<void> setRole(String username, UserRole role) async {
    final normalized = username.trim();
    if (normalized.isEmpty) throw ArgumentError.value(username, 'username');
    _users[normalized.toLowerCase()] = AppUser(
      username: normalized,
      role: role,
    );
  }
}

class UserRolePersistenceException implements Exception {
  const UserRolePersistenceException(this.message, this.cause);

  final String message;
  final Object cause;

  @override
  String toString() => message;
}
