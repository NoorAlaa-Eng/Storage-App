import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_repository.dart';
import '../models/app_user.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  throw StateError('SessionRepository must be provided at app startup.');
});

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, AppUser?>(SessionController.new);

class SessionController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() {
    return ref.watch(sessionRepositoryProvider).getCurrentUser();
  }

  Future<void> signIn(AppUser user) async {
    final normalizedUser = AppUser(
      username: user.username.trim(),
      role: user.role,
    );
    await ref.read(sessionRepositoryProvider).saveCurrentUser(normalizedUser);
    state = AsyncData(normalizedUser);
  }

  Future<void> signOut() async {
    await ref.read(sessionRepositoryProvider).clearSession();
    state = const AsyncData(null);
  }
}
