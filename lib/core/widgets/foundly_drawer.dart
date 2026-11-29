
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_strings.dart';
import '../services/locale_service.dart';
import '../theme/app_colors.dart';
import '../../features/auth/models/app_user.dart';
import '../../features/auth/services/auth_service.dart';
import '../../features/chats/screens/chats_screen.dart';
import '../../features/chats/services/chat_service.dart';

class FoundlyDrawer extends StatelessWidget {
  final AppUser user;
  final int selectedIndex;
  final void Function(int index)? onNavigate;

  const FoundlyDrawer({
    super.key,
    required this.user,
    this.selectedIndex = 4,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final langLabel =
        LocaleService.instance.locale.languageCode == 'ar'
            ? 'العربية'
            : LocaleService.instance.locale.languageCode == 'fr'
                ? 'Français'
                : 'English';

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // USER HEADER
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: FoundlyColors.mist,
                    child: const Icon(
                      Icons.person_outline,
                      color: FoundlyColors.electric,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name.isEmpty
                              ? 'Your Foundly profile'
                              : user.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'New member · ${user.xp} XP',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: FoundlyColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: FoundlyColors.border),

            // MAIN MENU
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  _drawerItem(
                    context,
                    Icons.people_outline,
                    S.t('community'),
                    0,
                  ),

                  _drawerItem(
                    context,
                    Icons.local_offer_outlined,
                    S.t('my_tags'),
                    1,
                  ),

                  _drawerItem(
                    context,
                    Icons.qr_code_scanner,
                    S.t('scan_portal'),
                    2,
                  ),

                  _drawerItem(
                    context,
                    Icons.shopping_bag_outlined,
                    S.t('store'),
                    3,
                  ),

                  // CHATS - FUNCTIONAL
                  _chatsItem(context),

                  _drawerItem(
                    context,
                    Icons.person_outline,
                    S.t('profile'),
                    4,
                  ),

                  // FINDER REWARD
                  ListTile(
                    leading: const Icon(Icons.card_giftcard),
                    title: Text(S.t('finder_reward')),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/rewards');
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: FoundlyColors.border),

            // PRIVACY
            ListTile(
              leading: const Icon(Icons.lock_outline, size: 20),
              title: Text(S.t('privacy_settings')),
              onTap: () {
                Navigator.pop(context);
                context.push('/privacy');
              },
            ),

            // LANGUAGE
            ListTile(
              leading: const Icon(Icons.language, size: 20),
              title: Text('${S.t('language')} · $langLabel'),
              onTap: () {
                Navigator.pop(context);
                context.push('/language');
              },
            ),

            // LOGOUT
            ListTile(
              leading: const Icon(
                Icons.logout,
                size: 20,
                color: FoundlyColors.danger,
              ),
              title: Text(
                S.t('log_out'),
                style: const TextStyle(
                  color: FoundlyColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                await AuthService.instance.signOut();

                if (context.mounted) {
                  context.go('/login');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= CHATS ITEM =================

  Widget _chatsItem(BuildContext context) {
    return AnimatedBuilder(
      animation: ChatService.instance,
      builder: (context, _) {
        final unread = ChatService.instance.totalUnread;

        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: ListTile(
            tileColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            dense: true,
            leading: const Icon(
              Icons.chat_bubble_outline,
              size: 20,
              color: FoundlyColors.midnight,
            ),
            title: Text(
              S.t('chats'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: FoundlyColors.midnight,
              ),
            ),
            trailing: unread > 0
                ? CircleAvatar(
                    radius: 10,
                    backgroundColor: FoundlyColors.electric,
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : null,
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ChatsScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ================= GENERAL DRAWER ITEM =================

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    int index, {
    String? badge,
  }) {
    final selected = index == selectedIndex;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        tileColor: selected
            ? FoundlyColors.mist
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        dense: true,
        leading: Icon(
          icon,
          size: 20,
          color: selected
              ? FoundlyColors.electric
              : FoundlyColors.midnight,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? FoundlyColors.electric
                : FoundlyColors.midnight,
          ),
        ),
        trailing: badge != null
            ? CircleAvatar(
                radius: 10,
                backgroundColor: FoundlyColors.electric,
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            : null,
        onTap: () {
          Navigator.pop(context);

          if (onNavigate != null && index >= 0) {
            onNavigate!(index);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 1),
                content: Text(
                  '$title — ready for teammate integration',
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
