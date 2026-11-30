import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/models/app_user.dart';
import '../../features/auth/services/auth_service.dart';
import '../l10n/app_strings.dart';
import '../services/locale_service.dart';
import '../theme/app_colors.dart';

/// Shared 5-tab navigation, extracted from the profile screen so every tab can
/// reuse the exact same bar.
class FoundlyBottomNav extends StatefulWidget {
  final int currentIndex;
  const FoundlyBottomNav({super.key, required this.currentIndex});

  @override
  State<FoundlyBottomNav> createState() => _FoundlyBottomNavState();
}

class _FoundlyBottomNavState extends State<FoundlyBottomNav> {
  static const List<String?> _routes = <String?>[
    '/community',
    '/tags',
    '/tags/scan',
    '/store',
    '/profile',
  ];

  /// Routes that must be pushed instead of replaced, so their own back button
  /// returns to the tab the user came from.
  static const Set<String> _pushRoutes = <String>{'/tags/scan'};

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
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
          children: List.generate(items.length, (index) {
            final selected = index == widget.currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () {
                  if (selected) return;
                  final route = _routes[index];
                  if (route == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 1),
                        content: Text(
                          '${items[index].$2} — ${S.t('common_coming_soon')}',
                        ),
                      ),
                    );
                    return;
                  }
                  if (_pushRoutes.contains(route)) {
                    context.push(route);
                  } else {
                    context.go(route);
                  }
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: selected
                        ? FoundlyColors.electric
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[index].$1,
                        size: 20,
                        color: selected
                            ? Colors.white
                            : FoundlyColors.mutedText,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        items[index].$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : FoundlyColors.mutedText,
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

class FoundlyDrawer extends StatefulWidget {
  final AppUser? user;
  const FoundlyDrawer({super.key, this.user});

  @override
  State<FoundlyDrawer> createState() => _FoundlyDrawerState();
}

class _FoundlyDrawerState extends State<FoundlyDrawer> {
  @override
  Widget build(BuildContext context) {
    final current = widget.user ?? AuthService.instance.currentUser;
    final langLabel = switch (LocaleService.instance.locale.languageCode) {
      'ar' => 'العربية',
      'fr' => 'Français',
      _ => 'English',
    };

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
                          (current?.name.isNotEmpty ?? false)
                              ? current!.name
                              : 'Your Foundly profile',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'New member · ${current?.xp ?? 0} XP',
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  _item(
                    context,
                    Icons.people_outline,
                    S.t('community'),
                    route: '/community',
                  ),
                  _item(
                    context,
                    Icons.local_offer_outlined,
                    S.t('my_tags'),
                    route: '/tags',
                  ),
                  _item(
                    context,
                    Icons.qr_code_scanner,
                    S.t('scan_portal'),
                    route: '/tags/scan',
                    push: true,
                  ),
                  _item(
                    context,
                    Icons.shopping_bag_outlined,
                    S.t('store'),
                    route: '/store',
                  ),
                  _item(
                    context,
                    Icons.chat_bubble_outline,
                    S.t('chats'),
                    badge: '2',
                  ),
                  _item(
                    context,
                    Icons.person_outline,
                    S.t('profile'),
                    route: '/profile',
                  ),
                  _item(
                    context,
                    Icons.card_giftcard,
                    S.t('finder_reward'),
                    route: '/rewards',
                    push: true,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: FoundlyColors.border),
            ListTile(
              leading: const Icon(Icons.lock_outline, size: 20),
              title: Text(
                S.t('privacy_settings'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => _navigate(context, '/privacy', push: true),
            ),
            ListTile(
              leading: const Icon(Icons.language, size: 20),
              title: Text(
                '${S.t('language')} · $langLabel',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => _navigate(context, '/language', push: true),
            ),
            ListTile(
              leading: const Icon(
                Icons.logout,
                size: 20,
                color: FoundlyColors.danger,
              ),
              title: Text(
                S.t('log_out'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: FoundlyColors.danger,
                ),
              ),
              onTap: () async {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                await AuthService.instance.signOut();
                router.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigate(BuildContext context, String route, {bool push = false}) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    if (push) {
      router.push(route);
    } else {
      router.go(route);
    }
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String title, {
    String? route,
    String? badge,
    bool push = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        dense: true,
        leading: Icon(icon, size: 20, color: FoundlyColors.midnight),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: FoundlyColors.midnight,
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
          if (route == null) {
            final messenger = ScaffoldMessenger.of(context);
            Navigator.of(context).pop();
            messenger.showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 1),
                content: Text('$title — ${S.t('common_coming_soon')}'),
              ),
            );
            return;
          }
          _navigate(context, route, push: push);
        },
      ),
    );
  }
}
