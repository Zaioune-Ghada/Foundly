import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/foundly_bottom_nav.dart';
import '../../../core/widgets/foundly_drawer.dart';
import '../../../core/widgets/foundly_notifications_button.dart';
import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../cubit/tags_cubit.dart';
import '../models/tag.dart';
import '../widgets/tag_card.dart';
import '../widgets/xp_level_card.dart';

class MyTagsScreen extends StatefulWidget {
  const MyTagsScreen({super.key});

  @override
  State<MyTagsScreen> createState() => _MyTagsScreenState();
}

class _MyTagsScreenState extends State<MyTagsScreen> {
  String? _ownerId;
  TagsCubit? _cubit;

  @override
  void initState() {
    super.initState();
    AuthService.instance.addListener(_onAuth);
    _onAuth();
  }

  void _onAuth() {
    // On a web refresh the profile may still be restoring, so wait for the
    // real uid instead of locking onto the demo id.
    final uid = AuthService.instance.currentUserId;
    if (uid == null || uid.isEmpty || uid == _ownerId) return;
    final old = _cubit;
    setState(() {
      _ownerId = uid;
      _cubit = TagsCubit(uid);
    });
    old?.close();
  }

  @override
  void dispose() {
    AuthService.instance.removeListener(_onAuth);
    _cubit?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final cubit = _cubit;

    // The drawer needs a non-null user, so fall back to a demo one.
    final drawerUser =
        user ??
        const AppUser(
          id: 'usr_demo_01',
          name: 'Maria Ines Raheb',
          username: '@maria.r',
          email: 'maria@ensia.edu.dz',
          xp: 0,
        );

    if (cubit == null) {
      return const Scaffold(
        backgroundColor: FoundlyColors.ice,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return BlocBuilder<TagsCubit, TagsState>(
      bloc: cubit,
      builder: (context, state) {
        final tags = state.tags;

        return Scaffold(
          backgroundColor: FoundlyColors.ice,
          drawer: FoundlyDrawer(user: drawerUser, selectedIndex: 1),
          appBar: AppBar(
            backgroundColor: FoundlyColors.ice,
            centerTitle: false,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                icon: const Icon(Icons.menu, color: FoundlyColors.midnight),
              ),
            ),
            title: Text(
              S.t('my_tags'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: FoundlyColors.midnight,
              ),
            ),
            actions: const [FoundlyNotificationsButton(), SizedBox(width: 6)],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              const XpLevelCard(),
              const SizedBox(height: 16),
              if (tags.isEmpty)
                const _EmptyTags()
              else
                for (var index = 0; index < tags.length; index++)
                  TagCard(
                    tag: tags[index],
                    initiallyExpanded: index == 0,
                    onOpenDetails: () =>
                        context.push('/tags/${tags[index].id}'),
                    onEdit: () => context.push('/tags/${tags[index].id}'),
                    onDelete: () => _confirmDelete(context, tags[index]),
                  ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/tags/scan'),
            backgroundColor: FoundlyColors.electric,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add, size: 20),
            label: Text(
              S.t('tag_add'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          bottomNavigationBar: const FoundlyBottomNav(currentIndex: 1),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Tag tag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('tag_delete')),
        content: Text('${tag.itemName} · ${tag.id}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t('common_cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: FoundlyColors.danger,
              minimumSize: const Size(0, 40),
            ),
            child: Text(S.t('tag_delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _cubit?.deleteTag(tag.id);
    }
  }
}

class _EmptyTags extends StatelessWidget {
  const _EmptyTags();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoundlyColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: FoundlyColors.mist,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: FoundlyColors.electric,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            S.t('tag_empty_title'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: FoundlyColors.midnight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            S.t('tag_empty_body'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: FoundlyColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
