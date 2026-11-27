import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/services/auth_service.dart';
import '../../features/profile/screens/account_sub_screens.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: (BuildContext context, GoRouterState state) {
      final isLoggedIn = AuthService.instance.currentUserId != null;
      final location = state.matchedLocation;

      final isPublicRoute = location == '/splash' ||
          location == '/language' ||
          location == '/login' ||
          location == '/register' ||
          location.startsWith('/t/');

      if (!isLoggedIn && !isPublicRoute) {
        return '/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/language', builder: (context, state) => const LanguageScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/profile/edit', builder: (context, state) => const EditProfileScreen()),
      GoRoute(path: '/privacy', builder: (context, state) => const PrivacySecurityScreen()),
      GoRoute(path: '/orders', builder: (context, state) => const OrderHistoryScreen()),
      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/rewards', builder: (context, state) => const FinderRewardScreen()),
    ],
  );
}
