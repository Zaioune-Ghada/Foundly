import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/foundly_bottom_nav.dart';
import '../../../core/widgets/foundly_drawer.dart';
import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../models/community_post.dart';
import '../models/post_enums.dart';
import '../services/community_service.dart';
import '../widgets/community_post_card.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _searchController = TextEditingController();
  PostCategory? _category;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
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
      listenable: CommunityService.instance,
      builder: (context, _) {
        final posts = CommunityService.instance.feed(
          category: _category,
          query: _query,
        );
        final hasFilters = _category != null || _query.trim().isNotEmpty;

        return Scaffold(
          backgroundColor: FoundlyColors.ice,
          drawer: FoundlyDrawer(user: drawerUser),
          appBar: AppBar(
            backgroundColor: FoundlyColors.ice,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                icon: const Icon(Icons.menu, color: FoundlyColors.midnight),
              ),
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    onPressed: () => context.push('/notifications'),
                    icon: const Icon(
                      Icons.notifications_none,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  PositionedDirectional(
                    end: 12,
                    top: 12,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: FoundlyColors.electric,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/community/create'),
            backgroundColor: FoundlyColors.electric,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add, size: 20),
            label: Text(
              S.t('community_post'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 110),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: FoundlyColors.mist,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  S.t('community_overline'),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: FoundlyColors.electric,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                S.t('community_title'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: FoundlyColors.midnight,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                S.t('community_subtitle'),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: S.t('community_search'),
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: FoundlyColors.mutedText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: FoundlyColors.mutedText,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: FoundlyColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: FoundlyColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(
                      color: FoundlyColors.electric,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _CategoryChip(
                      label: S.t('all'),
                      selected: _category == null,
                      onTap: () => setState(() => _category = null),
                    ),
                    for (final category in PostCategory.values) ...[
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: S.t(category.labelKey),
                        icon: category.icon,
                        selected: _category == category,
                        onTap: () => setState(() => _category = category),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    '${CommunityService.instance.activeCount} ${S.t('community_active_reports')}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        S.t('community_most_recent'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: FoundlyColors.electric,
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 18,
                        color: FoundlyColors.electric,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (posts.isEmpty)
                _EmptyFeed(
                  showClear: hasFilters,
                  onClear: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _category = null;
                    });
                  },
                )
              else
                for (final post in posts)
                  CommunityPostCard(
                    post: post,
                    isMine:
                        post.userId ==
                        (AuthService.instance.currentUserId ?? 'usr_demo_01'),
                    onSeen: () async {
                      await CommunityService.instance.markSeen(post.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(S.t('community_notified'))),
                      );
                    },
                    onEdit: () =>
                        context.push('/community/create', extra: post),
                    onDelete: () => _confirmDelete(post),
                    onReport: () => _info(context, S.t('community_report')),
                    onBlock: () => _info(context, S.t('community_block')),
                  ),
            ],
          ),
          bottomNavigationBar: const FoundlyBottomNav(currentIndex: 0),
        );
      },
    );
  }

  void _info(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$message — ${S.t('common_coming_soon')}')),
    );
  }

  Future<void> _confirmDelete(CommunityPost post) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('post_delete_confirm')),
        content: Text(post.title),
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
            child: Text(S.t('post_delete')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await CommunityService.instance.deletePost(post.id);
    messenger.showSnackBar(SnackBar(content: Text(S.t('post_deleted'))));
  }
}

class _CategoryChip extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip> {
  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? FoundlyColors.midnight : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? FoundlyColors.midnight : FoundlyColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                size: 16,
                color: selected ? Colors.white : FoundlyColors.midnight,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : FoundlyColors.midnight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatefulWidget {
  final bool showClear;
  final VoidCallback onClear;

  const _EmptyFeed({required this.showClear, required this.onClear});

  @override
  State<_EmptyFeed> createState() => _EmptyFeedState();
}

class _EmptyFeedState extends State<_EmptyFeed> {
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
              Icons.travel_explore,
              color: FoundlyColors.electric,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            S.t('community_empty_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: FoundlyColors.midnight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            S.t('community_empty_body'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: FoundlyColors.mutedText,
            ),
          ),
          if (widget.showClear) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: widget.onClear,
              child: Text(S.t('community_clear_filters')),
            ),
          ],
        ],
      ),
    );
  }
}
