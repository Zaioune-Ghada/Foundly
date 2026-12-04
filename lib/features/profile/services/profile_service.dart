import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";

import "../../auth/models/app_user.dart";
import "../../auth/services/auth_service.dart";

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<AppUser?> watchUserProfile(String userId) {
    if (userId.isEmpty || userId == "usr_demo_01") {
      return Stream.value(AuthService.instance.currentUser);
    }
    return _db.collection("users").doc(userId).snapshots().map((snap) {
      final data = snap.data();
      if (!snap.exists || data == null) {
        return AuthService.instance.currentUser;
      }
      return AppUser.fromMap(snap.id, data);
    });
  }

  Future<AppUser?> getUserProfile(String userId) async {
    if (userId.isEmpty || userId == "usr_demo_01") {
      return AuthService.instance.currentUser;
    }
    final snap = await _db.collection("users").doc(userId).get();
    final data = snap.data();
    if (!snap.exists || data == null) return AuthService.instance.currentUser;
    return AppUser.fromMap(snap.id, data);
  }

  Future<void> updateProfile({
    required String userId,
    required String name,
    required String username,
  }) async {
    final current = AuthService.instance.currentUser;
    if (current == null) return;

    final cleanName = name.trim();
    final cleanUsername = username.trim().startsWith("@")
        ? username.trim()
        : "@${username.trim()}";

    await FirebaseAuth.instance.currentUser?.updateDisplayName(cleanName);
    await AuthService.instance.updateLocalUser(
      current.copyWith(name: cleanName, username: cleanUsername),
    );
  }
}
