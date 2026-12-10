import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";

import "../../../core/services/analytics_service.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../../core/services/push_service.dart";
import "../models/app_user.dart";

class AuthService extends ChangeNotifier {
  AuthService._() {
    _initAuthListener();
  }

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AppUser? _currentUser;
  StreamSubscription? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;

  AppUser? get currentUser => _currentUser;

  /// Anonymous finders do not count as logged-in app users.
  String? get currentUserId {
    if (_currentUser != null) return _currentUser!.id;
    final u = _auth.currentUser;
    if (u == null || u.isAnonymous) return null;
    return u.uid;
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _db.collection("users").doc(uid);
  }

  void _initAuthListener() {
    FirebaseBootstrap.ensure().then((_) {
      _authSub?.cancel();
      _authSub = _auth.authStateChanges().listen((User? firebaseUser) async {
        _userSub?.cancel();
        _userSub = null;
        if (firebaseUser == null || firebaseUser.isAnonymous) {
          _currentUser = null;
          notifyListeners();
          return;
        }
        await _loadOrCreateUserDoc(firebaseUser);
      });
    });
  }

  /// Keeps _currentUser in sync with users/{uid} (live XP, profile edits).
  void _listenToUser(DocumentReference<Map<String, dynamic>> ref) {
    _userSub?.cancel();
    _userSub = ref.snapshots().listen((snap) {
      final data = snap.data();
      if (!snap.exists || data == null) return;
      _currentUser = AppUser.fromMap(snap.id, data);
      notifyListeners();
    });
  }

  Future _loadOrCreateUserDoc(User firebaseUser) async {
    final docRef = _userDoc(firebaseUser.uid);
    final snap = await docRef.get();
    final data = snap.data();

    if (snap.exists && data != null) {
      _currentUser = AppUser.fromMap(snap.id, data);
    } else {
      final fallbackName =
          (firebaseUser.displayName?.trim().isNotEmpty ?? false)
          ? firebaseUser.displayName!.trim()
          : (firebaseUser.email?.split("@").first ?? "Foundly User");
      final fallbackHandle =
          "@${fallbackName.toLowerCase().replaceAll(RegExp(r"[^a-z0-9._]"), "")}";

      final newUser = AppUser(
        id: firebaseUser.uid,
        name: fallbackName,
        username: fallbackHandle,
        email: firebaseUser.email ?? "",
        xp: 0,
        createdAt: DateTime.now(),
      );
      await docRef.set(newUser.toMap());
      _currentUser = newUser;
    }
    notifyListeners();
    _listenToUser(docRef);
    AnalyticsService.instance.setUser(firebaseUser.uid);
    unawaited(PushService.instance.registerForUser(firebaseUser.uid));
  }

  Future register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    await FirebaseBootstrap.ensure();

    final cleanName = name.trim();
    final cleanUsername = username.trim().startsWith("@")
        ? username.trim()
        : "@${username.trim()}";
    final cleanEmail = email.trim();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    final uid = credential.user!.uid;
    await credential.user!.updateDisplayName(cleanName);

    final user = AppUser(
      id: uid,
      name: cleanName,
      username: cleanUsername,
      email: cleanEmail,
      xp: 0,
      createdAt: DateTime.now(),
    );

    await _userDoc(uid).set(user.toMap());
    _currentUser = user;
    notifyListeners();
    _listenToUser(_userDoc(uid));
    AnalyticsService.instance.setUser(uid);
    AnalyticsService.instance.log("sign_up", {"method": "email"});
    unawaited(PushService.instance.registerForUser(uid));
    return user;
  }

  Future signIn({required String email, required String password}) async {
    await FirebaseBootstrap.ensure();
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (credential.user != null) {
      await _loadOrCreateUserDoc(credential.user!);
      AnalyticsService.instance.log("login", {"method": "email"});
    }
  }

  Future updateLocalUser(AppUser updated) async {
    await FirebaseBootstrap.ensure();
    await _userDoc(updated.id).set(updated.toMap(), SetOptions(merge: true));
    _currentUser = updated;
    notifyListeners();
  }

  Future addXp(int delta) async {
    final user = _currentUser;
    if (user == null) return;
    final nextXp = (user.xp + delta).clamp(0, 999999);
    await updateLocalUser(user.copyWith(xp: nextXp));
  }

  Future signOut() async {
    await FirebaseBootstrap.ensure();
    await PushService.instance.handleSignOut(_currentUser?.id);
    AnalyticsService.instance.log("logout");
    AnalyticsService.instance.setUser(null);
    _userSub?.cancel();
    _userSub = null;
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  String mapAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case "email-already-in-use":
          return "This email is already registered.";
        case "invalid-email":
          return "Please enter a valid email address.";
        case "weak-password":
          return "Password must be at least 6 characters.";
        case "user-not-found":
        case "wrong-password":
        case "invalid-credential":
          return "Invalid email or password.";
        case "too-many-requests":
          return "Too many attempts. Please wait a moment and try again.";
        case "network-request-failed":
          return "Network error. Check your internet connection.";
      }
    }
    return "Authentication failed. Please check your details and try again.";
  }
}
