import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/app_strings.dart';

/// Called by the OS when a data-only message arrives while the app is closed.
/// Notification payloads are displayed by the system, so there is nothing to
/// do here yet.
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {}

/// Firebase Cloud Messaging on the client side.
///
/// Receiving is free on the Spark plan. Sending is done by the Supabase Edge
/// Function `send-push`, because no trusted server may run inside the app.
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  /// Optional build-time key for web push:
  /// `--dart-define=FCM_VAPID_KEY=...`
  static const String _vapidKey = String.fromEnvironment('FCM_VAPID_KEY');

  /// Used to show a small banner when a push arrives in the foreground.
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Set from `main.dart` so this service does not depend on the router.
  VoidCallback? onOpenNotifications;

  bool _initialized = false;
  bool _registered = false;
  String? _uid;
  String? _lastToken;
  StreamSubscription<String>? _refreshSub;

  bool get _supported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  /// Wires the foreground/background/tap listeners. Safe to call once.
  Future<void> initialize() async {
    if (_initialized || !_supported) return;
    _initialized = true;
    try {
      // The background handler only exists on mobile; on web the service
      // worker displays the notification instead.
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
      }
      FirebaseMessaging.onMessage.listen(_showInForeground);
      FirebaseMessaging.onMessageOpenedApp.listen(
        (_) => onOpenNotifications?.call(),
      );
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) onOpenNotifications?.call();
    } catch (_) {
      // Messaging is unavailable (e.g. desktop, missing web config). The rest
      // of the app must still work.
    }
  }

  /// Requests permission and stores this device's FCM token under the user.
  Future<void> registerForUser(String uid) async {
    if (!_supported) return;
    if (_registered && _uid == uid) return;
    _uid = uid;

    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      if (kIsWeb && _vapidKey.isEmpty) {
        debugPrint(
          'FCM: web push needs --dart-define=FCM_VAPID_KEY=<key> at build time.',
        );
        return;
      }

      final token = await messaging.getToken(
        vapidKey: kIsWeb ? _vapidKey : null,
      );
      if (token == null || token.isEmpty) return;

      _lastToken = token;
      await _saveToken(uid, token);
      _refreshSub ??= messaging.onTokenRefresh.listen((value) async {
        _lastToken = value;
        final current = _uid;
        if (current != null) await _saveToken(current, value);
      });
      _registered = true;
    } catch (_) {
      // Permission denied, unsupported platform or bad web config.
    }
  }

  /// Removes this device's token for the user who is signing out.
  Future<void> handleSignOut(String? uid) async {
    final currentUid = uid ?? _uid;
    final token = _lastToken;
    if (currentUid != null && token != null) {
      try {
        await _deviceDoc(currentUid, token).delete();
      } catch (_) {
        // Best effort only.
      }
    }
    _registered = false;
    _uid = null;
  }

  /// Asks the Edge Function to push an already-written notification.
  ///
  /// The function verifies the Firebase ID token and checks that the caller
  /// really created the notification, so this call cannot spoof pushes.
  Future<void> notify({
    required String recipientUid,
    required String notificationId,
  }) async {
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null) return;

      await Supabase.instance.client.functions.invoke(
        'send-push',
        body: {'recipientUid': recipientUid, 'notificationId': notificationId},
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (_) {
      // Push is best effort: the in-app notification already exists.
    }
  }

  DocumentReference<Map<String, dynamic>> _deviceDoc(String uid, String token) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('devices')
        .doc(token);
  }

  Future<void> _saveToken(String uid, String token) async {
    try {
      await _deviceDoc(uid, token).set({
        'token': token,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // A missing rule or offline device should not block sign-in.
    }
  }

  void _showInForeground(RemoteMessage message) {
    final notification = message.notification;
    final title =
        notification?.title ?? '${message.data['title'] ?? 'Foundly'}';
    final body = notification?.body ?? '${message.data['body'] ?? ''}';

    final messenger = messengerKey.currentState;
    if (messenger == null) return;

    messenger.showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (body.isNotEmpty)
              Text(body, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        duration: const Duration(seconds: 4),
        action: onOpenNotifications == null
            ? null
            : SnackBarAction(
                label: S.t('common_open'),
                onPressed: () => onOpenNotifications?.call(),
              ),
      ),
    );
  }
}
