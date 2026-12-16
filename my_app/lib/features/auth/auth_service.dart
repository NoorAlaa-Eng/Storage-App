import '../../core/constants/app_constants.dart';
import 'data/user_role_repository.dart';
import 'models/app_user.dart';

abstract interface class AuthService {
  Future<AppUser?> authenticate({
    required String username,
    required String password,
  });
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

final class DemoAuthService implements AuthService {
  const DemoAuthService({
    this.simulatedDelay = const Duration(milliseconds: 550),
  });

  final Duration simulatedDelay;

  @override
  Future<AppUser?> authenticate({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(simulatedDelay);
    if (username.trim().isEmpty || password != AppConstants.demoPassword) {
      return null;
    }
    return AppUser(username: username.trim(), role: UserRole.admin);
  }
}

final class LocalAuthService implements AuthService {
  const LocalAuthService(this._userRoles);

  final UserRoleRepository _userRoles;

  @override
  Future<AppUser?> authenticate({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (normalizedUsername.isEmpty || password != AppConstants.demoPassword) {
      return null;
    }
    return AppUser(
      username: normalizedUsername,
      role: await _userRoles.roleFor(normalizedUsername),
    );
  }
}
