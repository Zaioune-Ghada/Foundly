import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_strings.dart';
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
                padding: const EdgeInsetsDirectional.only(start: 14, top: 8, bottom: 8),
                child: InkWell(
                  onTap: () => Scaffold.of(ctx).openDrawer(),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: FoundlyColors.border),
                    ),
                    child: const Icon(Icons.menu, color: FoundlyColors.midnight, size: 20),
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
          drawer: _FoundlyDrawer(user: user),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ProfileInfo(user: user),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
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
          bottomNavigationBar: _FoundlyBottomNav(currentIndex: 4),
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
      trailing: const Icon(Icons.chevron_right, color: FoundlyColors.mutedText, size: 20),
    );
  }
}

class _FoundlyBottomNav extends StatelessWidget {
  final int currentIndex;
  const _FoundlyBottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.people_outline, S.t('community')),
      (Icons.local_offer_outlined, S.t('my_tags')),
      (Icons.qr_code_scanner, S.t('scan_portal')),
      (Icons.shopping_bag_outlined, S.t('store')),
      (Icons.person, S.t('profile')),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: FoundlyColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (i) {
            final selected = i == currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () {
                  if (!selected) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 1),
                        content: Text('${items[i].$2} — ready for teammate integration'),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? FoundlyColors.electric : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].$1,
                        size: 20,
                        color: selected ? Colors.white : FoundlyColors.mutedText,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        items[i].$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : FoundlyColors.mutedText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _FoundlyDrawer extends StatelessWidget {
  final AppUser user;
  const _FoundlyDrawer({required this.user});

  @override
  Widget build(BuildContext context) {
    final langLabel = LocaleService.instance.locale.languageCode == 'ar'
        ? 'العربية'
        : LocaleService.instance.locale.languageCode == 'fr'
            ? 'Français'
            : 'English';

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: FoundlyColors.mist,
                    child: const Icon(Icons.person_outline, color: FoundlyColors.electric),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name.isEmpty ? 'Your Foundly profile' : user.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'New member · ${user.xp} XP',
                          style: const TextStyle(fontSize: 11.5, color: FoundlyColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: FoundlyColors.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  _drawerItem(context, Icons.people_outline, S.t('community'), false, null),
                  _drawerItem(context, Icons.local_offer_outlined, S.t('my_tags'), false, null),
                  _drawerItem(context, Icons.qr_code_scanner, S.t('scan_portal'), false, null),
                  _drawerItem(context, Icons.shopping_bag_outlined, S.t('store'), false, null),
                  _drawerItem(context, Icons.chat_bubble_outline, S.t('chats'), false, null, badge: '2'),
                  _drawerItem(context, Icons.person_outline, S.t('profile'), true, () => Navigator.pop(context)),
                  _drawerItem(context, Icons.card_giftcard, S.t('finder_reward'), false, () {
                    Navigator.pop(context);
                    context.push('/rewards');
                  }),
                ],
              ),
            ),
            const Divider(height: 1, color: FoundlyColors.border),
            ListTile(
              leading: const Icon(Icons.lock_outline, size: 20),
              title: Text(S.t('privacy_settings'), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                context.push('/privacy');
              },
            ),
            ListTile(
              leading: const Icon(Icons.language, size: 20),
              title: Text(
                '${S.t('language')} · $langLabel',
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                context.push('/language');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, size: 20, color: FoundlyColors.danger),
              title: Text(
                S.t('log_out'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: FoundlyColors.danger,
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

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    bool selected,
    VoidCallback? onTap, {
    String? badge,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        tileColor: selected ? FoundlyColors.mist : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        dense: true,
        leading: Icon(icon, size: 20, color: selected ? FoundlyColors.electric : FoundlyColors.midnight),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? FoundlyColors.electric : FoundlyColors.midnight,
          ),
        ),
        trailing: badge != null
            ? CircleAvatar(
                radius: 10,
                backgroundColor: FoundlyColors.electric,
                child: Text(badge, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w800)),
              )
            : null,
        onTap: onTap ??
            () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(duration: const Duration(seconds: 1), content: Text('$title — ready for teammate integration')),
              );
            },
      ),
    );
  }
}
