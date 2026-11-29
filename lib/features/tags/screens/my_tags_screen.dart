import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/foundly_bottom_nav.dart';
import '../../../core/widgets/foundly_drawer.dart';
import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../models/tag.dart';
import '../services/tag_service.dart';
import '../widgets/tag_card.dart';
import '../widgets/xp_level_card.dart';

class MyTagsScreen extends StatelessWidget {
  const MyTagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final ownerId = user?.id ?? 'usr_demo_01';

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

    return ListenableBuilder(
      listenable: TagService.instance,
      builder: (context, _) {
        final tags = TagService.instance.tagsFor(ownerId);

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
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 14),
                child: TextButton.icon(
                  onPressed: () => context.push('/tags/scan'),
                  icon: const Icon(Icons.add, size: 18, color: Colors.white),
                  label: Text(
                    S.t('tag_add'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: FoundlyColors.electric,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              Text(
                S.t('my_tags'),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  color: FoundlyColors.midnight,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                S.t('tags_subtitle'),
                style: const TextStyle(
                  fontSize: 13,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const SizedBox(height: 18),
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
      await TagService.instance.deleteTag(tag.id);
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
