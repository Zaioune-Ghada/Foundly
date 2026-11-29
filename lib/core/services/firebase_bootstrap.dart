import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

/// Lazily initialises Firebase.
///
/// `lib/main.dart` is owned by the auth/profile work, so feature services call
/// [ensure] themselves. It is idempotent: once `Firebase.initializeApp` has run
/// (here or in `main.dart` later) every call is a no-op.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static Future<void>? _pending;

  static Future<void> ensure() {
    if (Firebase.apps.isNotEmpty) return Future<void>.value();
    return _pending ??= _initialize();
  }

  static Future<void> _initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (error) {
      _pending = null;
      if (kDebugMode) {
        debugPrint('FirebaseBootstrap: initialisation failed — $error');
      }
      rethrow;
    }
  }
}
