import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Firebase Analytics wrapper.
///
/// Every call is best effort: a blocked SDK or missing platform support must
/// never break a screen, so errors are swallowed and the app keeps working.
class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService instance = AnalyticsService._();

  FirebaseAnalytics? _analytics;
  String? _lastScreen;
  String? _lastUser;

  bool get _supported {
    if (kIsWeb) return true;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      default:
        return false;
    }
  }

  Future<void> initialize() async {
    if (!_supported || _analytics != null) return;
    try {
      final analytics = FirebaseAnalytics.instance;
      _analytics = analytics;
      await analytics.setAnalyticsCollectionEnabled(true);
    } catch (error) {
      debugPrint('Analytics init failed: $error');
    }
  }

  /// Called by the router, so screens are grouped by path pattern instead of
  /// raw ids (`/tags/:tagId`, never `/tags/TAG-1234`).
  void trackRoutes(GoRouter router) {
    void report() {
      final config = router.routerDelegate.currentConfiguration;
      final name = config.fullPath.isNotEmpty
          ? config.fullPath
          : config.uri.path;
      screen(name);
    }

    router.routerDelegate.addListener(report);
    report();
  }

  void screen(String name) {
    final analytics = _analytics;
    if (analytics == null || name.isEmpty || name == _lastScreen) return;
    _lastScreen = name;
    unawaited(
      analytics
          .logScreenView(screenName: name, screenClass: 'FoundlyScreen')
          .catchError((Object error) {
            debugPrint('Analytics screen "$name" failed: $error');
          }),
    );
  }

  void log(String name, [Map<String, Object?>? parameters]) {
    final analytics = _analytics;
    if (analytics == null) return;

    final clean = <String, Object>{};
    parameters?.forEach((key, value) {
      if (value != null) clean[key] = value;
    });

    unawaited(
      analytics
          .logEvent(name: name, parameters: clean.isEmpty ? null : clean)
          .catchError((Object error) {
            debugPrint('Analytics event "$name" failed: $error');
          }),
    );
  }

  void setUser(String? uid) {
    final analytics = _analytics;
    if (analytics == null || _lastUser == uid) return;
    _lastUser = uid;
    unawaited(
      analytics.setUserId(id: uid).catchError((Object error) {
        debugPrint('Analytics user id failed: $error');
      }),
    );
  }
}
