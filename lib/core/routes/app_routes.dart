
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/services/auth_service.dart';
import '../../features/community/models/community_post.dart';
import '../../features/community/screens/community_screen.dart';
import '../../features/community/screens/create_post_screen.dart';
import '../../features/finder/screens/finder_item_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/profile/screens/account_sub_screens.dart'
    hide NotificationsScreen, FinderRewardScreen;
import '../../features/profile/screens/finder_reward_screen.dart';import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/store/screens/store_screen.dart';
import '../../features/tags/screens/create_tag_screen.dart';
import '../../features/tags/screens/my_tags_screen.dart';
import '../../features/tags/screens/scan_to_link_screen.dart';
import '../../features/tags/screens/tag_details_screen.dart';
import '../../features/tags/cubit/scan_cubit.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',

    redirect: (BuildContext context, GoRouterState state) {
      final isLoggedIn = AuthService.instance.currentUserId != null;
      final location = state.matchedLocation;

      // Public routes: accessible without authentication.
      final isPublicRoute =
          location == '/splash' ||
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
      // ---------- Auth & onboarding ----------
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguageScreen(),
      ),

      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ---------- PUBLIC FINDER PORTAL ----------
      // Accessible without login when scanning a QR code.
      GoRoute(
        path: '/t/:tagId',
        builder: (context, state) => FinderItemScreen(
          tagId: state.pathParameters['tagId']!,
        ),
      ),

      // ---------- Community ----------
      GoRoute(
        path: '/community',
        builder: (context, state) => const CommunityScreen(),
      ),

      GoRoute(
        path: '/community/create',
        builder: (context, state) => CreatePostScreen(
          initialPost: state.extra is CommunityPost
              ? state.extra! as CommunityPost
              : null,
        ),
      ),

      // ---------- Tags ----------
      GoRoute(
        path: '/tags',
        builder: (context, state) => const MyTagsScreen(),
      ),

      // '/tags/scan' and '/tags/create' must stay BEFORE '/tags/:tagId'
      GoRoute(
        path: '/tags/scan',
        builder: (context, state) => ScanToLinkScreen(
          initialMode: state.uri.queryParameters['mode'] == 'finder'
              ? ScanMode.findTag
              : ScanMode.linkTag,
        ),
      ),

      GoRoute(
        path: '/tags/create',
        builder: (context, state) =>
            CreateTagScreen(
              initialCode: state.uri.queryParameters['code'],
            ),
      ),

      GoRoute(
        path: '/tags/:tagId',
        builder: (context, state) =>
            TagDetailsScreen(
              tagId: state.pathParameters['tagId']!,
            ),
      ),

      // ---------- Store ----------
      GoRoute(
        path: '/store',
        builder: (context, state) => const StoreScreen(),
      ),

      // ---------- Profile & account ----------
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),

      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacySecurityScreen(),
      ),

      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderHistoryScreen(),
      ),

      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      GoRoute(
        path: '/rewards',
        builder: (context, state) => const FinderRewardScreen(),
      ),
    ],
  );
}
