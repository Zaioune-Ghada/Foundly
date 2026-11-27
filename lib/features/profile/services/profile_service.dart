import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  Stream<AppUser?> watchUserProfile(String userId) async* {
    yield AuthService.instance.currentUser;
    await for (final _ in _authTick()) {
      yield AuthService.instance.currentUser;
    }
  }

  Stream<void> _authTick() async* {
    var last = AuthService.instance.currentUser;
    while (true) {
      await Future.delayed(const Duration(milliseconds: 250));
      final current = AuthService.instance.currentUser;
      if (!identical(current, last)) {
        last = current;
        yield null;
      }
    }
  }

  Future<AppUser?> getUserProfile(String userId) async {
    return AuthService.instance.currentUser;
  }

  Future<void> updateProfile({
    required String userId,
    required String name,
    required String username,
  }) async {
    final current = AuthService.instance.currentUser;
    if (current == null) return;

    final cleanUsername = username.trim().startsWith('@')
        ? username.trim()
        : '@${username.trim()}';

    await AuthService.instance.updateLocalUser(
      current.copyWith(
        name: name.trim(),
        username: cleanUsername,
      ),
    );
  }
}
