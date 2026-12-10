import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/platform/url_strategy.dart';
import 'core/routes/app_routes.dart';
import 'core/services/analytics_service.dart';
import 'core/services/firebase_bootstrap.dart';
import 'core/services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();

  await FirebaseBootstrap.ensure();

  unawaited(AnalyticsService.instance.initialize());
  AnalyticsService.instance.trackRoutes(AppRoutes.router);

  // Initialize Supabase and forward the Firebase ID token for Storage
  // authentication. Media is optional: if Supabase is unreachable the app must
  // still start and everything except image upload/display keeps working.
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
      accessToken: () async {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) return null;
        return user.getIdToken();
      },
    );
  } catch (error) {
    debugPrint('Supabase init failed (media disabled): $error');
  }

  PushService.instance.onOpenNotifications = () =>
      AppRoutes.router.go('/notifications');
  unawaited(PushService.instance.initialize());

  // Refresh Firebase ID token to include updated custom claims.
  await FirebaseAuth.instance.currentUser?.getIdToken(true);

  runApp(const FoundlyApp());
}
