import 'package:flutter/foundation.dart';
import '../models/app_user.dart';

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  String? get currentUserId => _currentUser?.id;

  Future<AppUser> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final cleanUsername = username.trim().startsWith('@')
        ? username.trim()
        : '@${username.trim()}';

    _currentUser = AppUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      username: cleanUsername,
      email: email.trim(),
      xp: 0,
      createdAt: DateTime.now(),
    );
    notifyListeners();
    return _currentUser!;
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser ??= AppUser(
      id: 'usr_demo_01',
      name: 'Maria Ines Raheb',
      username: '@maria.r',
      email: email.trim(),
      xp: 0,
      createdAt: DateTime.now(),
    );
    notifyListeners();
  }

  Future<void> updateLocalUser(AppUser updated) async {
    _currentUser = updated;
    notifyListeners();
  }

  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
  }

  String mapAuthError(Object e) {
    return 'Authentication failed. Please check your details and try again.';
  }
}
