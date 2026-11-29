
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';

import '../../../core/widgets/foundly_drawer.dart';
import '../../../core/widgets/foundly_bottom_nav.dart';
import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../../store/screens/store_screen.dart';
import '../services/profile_service.dart';
import '../widgets/profile_info.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _navigate(BuildContext context, int index) {
    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const StoreScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          content: Text(
            '${[
              S.t('community'),
              S.t('my_tags'),
              S.t('scan_portal'),
              S.t('store'),
              S.t('profile'),
            ][index]} — ready for teammate integration',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = AuthService.instance.currentUserId ?? 'usr_demo_01';

    return StreamBuilder<AppUser?>(
      stream: ProfileService.instance.watchUserProfile(userId),
      builder: (context, snapshot) {
        final user = snapshot.data ??
            AuthService.instance.currentUser ??
            const AppUser(
              id: 'usr_demo_01',
              name: 'Maria Ines Raheb',
              username: '@maria.r',
              email: 'maria@ensia.edu.dz',
              xp: 0,
            );

        return Scaffold(
          backgroundColor: FoundlyColors.ice,
          appBar: AppBar(
            backgroundColor: FoundlyColors.ice,
            elevation: 0,
            centerTitle: false,
            leading: Builder(
              builder: (ctx) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 14,
                  top: 8,
                  bottom: 8,
                ),
                child: InkWell(
                  onTap: () => Scaffold.of(ctx).openDrawer(),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: FoundlyColors.border),
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: FoundlyColors.midnight,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            title: Text(
              S.t('profile'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: FoundlyColors.midnight,
              ),
            ),
          ),

          drawer: FoundlyDrawer(
            user: user,
            selectedIndex: 4,
            onNavigate: (index) => _navigate(context, index),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ProfileInfo(user: user),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 4,
                  bottom: 8,
                ),
                child: Text(
                  S.t('account_prefs'),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: FoundlyColors.mutedText,
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.person_outline,
                      title: S.t('account'),
                      onTap: () => context.push('/profile/edit'),
                    ),
                    const Divider(height: 1, color: FoundlyColors.border),
                    _SettingsRow(
                      icon: Icons.notifications_none,
                      title: S.t('notifications'),
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(height: 1, color: FoundlyColors.border),
                    _SettingsRow(
                      icon: Icons.lock_outline,
                      title: S.t('privacy_security'),
                      onTap: () => context.push('/privacy'),
                    ),
                    const Divider(height: 1, color: FoundlyColors.border),
                    _SettingsRow(
                      icon: Icons.inventory_2_outlined,
                      title: S.t('order_history'),
                      onTap: () => context.push('/orders'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: FoundlyBottomNav(
            currentIndex: 4,
            onTap: (index) => _navigate(context, index),
          ),
        );
      },
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: FoundlyColors.mist,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 19, color: FoundlyColors.electric),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: FoundlyColors.midnight,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: FoundlyColors.mutedText,
        size: 20,
      ),
    );
  }
}
