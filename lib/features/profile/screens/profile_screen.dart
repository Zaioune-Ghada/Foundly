import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/locale_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/profile_info.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = AuthService.instance.currentUserId;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    return StreamBuilder<AppUser?>(
      stream: ProfileService.instance.watchUserProfile(userId),
      builder: (context, snapshot) {
        final user = snapshot.data ??
            AppUser(
              id: userId,
              name: AuthService.instance.currentUser?.name ?? 'Foundly Member',
              username: '@member',
              email: AuthService.instance.currentUser?.email ?? '',
            );

        return Scaffold(
          backgroundColor: FoundlyColors.ice,
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit profile',
                onPressed: () => context.push('/profile/edit'),
              ),
            ],
          ),
          drawer: _FoundlyDrawer(user: user),
          body: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    ProfileInfo(user: user),
                    const SizedBox(height: 18),
                    const Padding(
                      padding: EdgeInsetsDirectional.only(start: 4, bottom: 8),
                      child: Text(
                        'ACCOUNT & PREFERENCES',
                        style: TextStyle(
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
                            title: 'Account',
                            subtitle: 'Edit display name & username',
                            onTap: () => context.push('/profile/edit'),
                          ),
                          const Divider(height: 1, color: FoundlyColors.border),
                          _SettingsRow(
                            icon: Icons.shield_outlined,
                            title: 'Privacy & security',
                            subtitle: 'Hide email & phone · Always on',
                            trailingBadge: 'PROTECTED',
                            onTap: () => _showPrivacySheet(context),
                          ),
                          const Divider(height: 1, color: FoundlyColors.border),
                          _SettingsRow(
                            icon: Icons.language,
                            title: 'Language',
                            subtitle: 'Arabic (RTL), Français, English',
                            onTap: () => context.push('/language'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: _SettingsRow(
                        icon: Icons.logout,
                        iconColor: FoundlyColors.danger,
                        titleColor: FoundlyColors.danger,
                        title: 'Log out',
                        subtitle: 'Sign out of your Foundly account',
                        onTap: () async {
                          await AuthService.instance.signOut();
                          if (context.mounted) context.go('/login');
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  void _showPrivacySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy & security',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: FoundlyColors.midnight,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.visibility_off, color: FoundlyColors.success),
              title: const Text(
                'Hide email & phone',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Always on — cannot be turned off'),
              trailing: const Icon(Icons.lock, color: FoundlyColors.success),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;
  final String? trailingBadge;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
    this.trailingBadge,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: (iconColor ?? FoundlyColors.electric).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: iconColor ?? FoundlyColors.electric),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: titleColor ?? FoundlyColors.midnight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: FoundlyColors.mutedText),
      ),
      trailing: trailingBadge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: FoundlyColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                trailingBadge!,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.success,
                ),
              ),
            )
          : const Icon(Icons.chevron_right, color: FoundlyColors.mutedText),
    );
  }
}

class _FoundlyDrawer extends StatelessWidget {
  final AppUser user;
  const _FoundlyDrawer({required this.user});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/images/logo.png', height: 42),
                  const SizedBox(height: 16),
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  Text(
                    'New member · ${user.xp} XP',
                    style: const TextStyle(
                      fontSize: 12,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: FoundlyColors.border),
            ListTile(
              leading: const Icon(Icons.person_outline, color: FoundlyColors.electric),
              title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w700)),
              selected: true,
              selectedTileColor: FoundlyColors.mist,
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit profile'),
              onTap: () {
                Navigator.pop(context);
                context.push('/profile/edit');
              },
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              trailing: Text(
                LocaleService.instance.locale.languageCode == 'ar'
                    ? 'العربية'
                    : LocaleService.instance.locale.languageCode.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: FoundlyColors.electric,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                context.push('/language');
              },
            ),
            const Spacer(),
            const Divider(height: 1, color: FoundlyColors.border),
            ListTile(
              leading: const Icon(Icons.logout, color: FoundlyColors.danger),
              title: const Text(
                'Log out',
                style: TextStyle(
                  color: FoundlyColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                await AuthService.instance.signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
