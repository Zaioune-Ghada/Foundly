import 'package:flutter/material.dart';

import 'screens/chat_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/store.dart';
import 'screens/mytags.dart';
import 'screens/post_lost_item_screen.dart';
import 'screens/scan_to_link_screen.dart';
import 'theme/app_colors.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const FoundlyApp());
}

class FoundlyApp extends StatelessWidget {
  const FoundlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foundly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
      ),
      builder: (context, child) {
        return Container(
          color: Colors.white,
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/home': (_) => const MainShell(),
        '/profile': (_) => const ProfileScreen(),
        '/chat': (_) => const ChatScreen(),
        '/store': (_) => const StoreScreen(),
        '/my-tags': (_) => const MyTagsScreen(),
        '/post-lost-item': (_) => const PostLostItemScreen(),
        '/scan-to-link': (_) => const ScanToLinkScreen(),
      },
    );
  }
}
