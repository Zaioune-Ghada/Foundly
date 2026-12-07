
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/foundly_drawer.dart';
import '../../../core/widgets/foundly_bottom_nav.dart';
import '../../../core/widgets/foundly_notifications_button.dart';
import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/profile_info.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Use the authenticated user's actual ID.
    // Never use a demo ID for Firestore queries.
    final userId = AuthService.instance.currentUserId;

    final profileStream = userId == null
        ? Stream<AppUser?>.value(null)
        : ProfileService.instance.watchUserProfile(userId);

    return StreamBuilder<AppUser?>(
      stream: profileStream,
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
              builder: (ctx) => IconButton(
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                icon: const Icon(
                  Icons.menu,
                  color: FoundlyColors.midnight,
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
            actions: const [
              FoundlyNotificationsButton(),
              SizedBox(width: 6),
            ],
          ),
          drawer: FoundlyDrawer(user: user, selectedIndex: 4),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _LiveProfileStats(
                user: user,
                userId: userId,
              ),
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
                    const Divider(
                      height: 1,
                      color: FoundlyColors.border,
                    ),
                    _SettingsRow(
                      icon: Icons.notifications_none,
                      title: S.t('notifications'),
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(
                      height: 1,
                      color: FoundlyColors.border,
                    ),
                    _SettingsRow(
                      icon: Icons.lock_outline,
                      title: S.t('privacy_security'),
                      onTap: () => context.push('/privacy'),
                    ),
                    const Divider(
                      height: 1,
                      color: FoundlyColors.border,
                    ),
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
          bottomNavigationBar: const FoundlyBottomNav(
            currentIndex: 4,
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------
// Live Firestore profile statistics
// ------------------------------------------------------------

class _LiveProfileStats extends StatelessWidget {
  final AppUser user;
  final String? userId;

  const _LiveProfileStats({
    required this.user,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    if (userId == null || userId!.isEmpty) {
      return ProfileInfo(user: user);
    }

    final db = FirebaseFirestore.instance;

    // Tags owned by the current user.
    final tagsStream = db
        .collection('tags')
        .where('ownerId', isEqualTo: userId)
        .snapshots();

    // Orders placed by the current user.
    final ordersStream = db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots();

    // Chats in which the current user participates.
    final chatsStream = db
        .collection('chats')
        .where('participantIds', arrayContains: userId)
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: tagsStream,
      builder: (context, tagsSnapshot) {
        final tagsCount = tagsSnapshot.data?.docs.length ?? 0;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: ordersStream,
          builder: (context, ordersSnapshot) {
            final ordersCount = ordersSnapshot.data?.docs.length ?? 0;

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: chatsStream,
              builder: (context, chatsSnapshot) {
                // Count only successfully confirmed returns.
                final returnsCount = chatsSnapshot.data?.docs
                        .where(
                          (doc) => doc.data()['status'] == 'returned',
                        )
                        .length ??
                    0;

                return ProfileInfo(
                  user: user,
                  tagsCount: tagsCount,
                  returnsCount: returnsCount,
                  ordersCount: ordersCount,
                );
              },
            );
          },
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
        child: Icon(
          icon,
          size: 19,
          color: FoundlyColors.electric,
        ),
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
