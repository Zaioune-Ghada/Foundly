import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/foundly_map.dart';
import '../../../core/widgets/storage_image.dart';
import '../models/community_post.dart';
import '../models/post_enums.dart';

class CommunityPostCard extends StatefulWidget {
  final CommunityPost post;

  /// True when the signed-in user owns the report: no "I've seen it" button,
  /// edit and delete actions instead.
  final bool isMine;
  final VoidCallback onSeen;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onRecover;
  final VoidCallback? onReport;
  final VoidCallback? onBlock;

  const CommunityPostCard({
    super.key,
    required this.post,
    this.isMine = false,
    required this.onSeen,
    this.onEdit,
    this.onDelete,
    this.onRecover,
    this.onReport,
    this.onBlock,
  });

  @override
  State<CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<CommunityPostCard> {
  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final isActive = post.status == PostStatus.active;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoundlyColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Badge(
                label: isActive ? S.t('status_lost') : S.t('status_recovered'),
                color: isActive ? FoundlyColors.warning : FoundlyColors.success,
              ),
              const SizedBox(width: 10),
              Icon(
                post.category.icon,
                size: 15,
                color: FoundlyColors.mutedText,
              ),
              const SizedBox(width: 5),
              Text(
                S.t(post.category.labelKey).toUpperCase(),
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: FoundlyColors.mutedText,
                ),
              ),
              const Spacer(),
              if (widget.isMine)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: FoundlyColors.mist,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    S.t('community_your_post'),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: FoundlyColors.electric,
                    ),
                  ),
                )
              else
                SizedBox(
                  width: 28,
                  height: 28,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    icon: const Icon(
                      Icons.more_horiz,
                      color: FoundlyColors.mutedText,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) {
                      if (value == 'report') widget.onReport?.call();
                      if (value == 'block') widget.onBlock?.call();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'report',
                        child: Text(S.t('community_report')),
                      ),
                      PopupMenuItem(
                        value: 'block',
                        child: Text(S.t('community_block')),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            post.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: FoundlyColors.midnight,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${S.t('community_posted')} · ${_ago(post.createdAt)}',
            style: const TextStyle(
              fontSize: 12,
              color: FoundlyColors.mutedText,
            ),
          ),
          if (post.photoCount > 0) ...[
            const SizedBox(height: 12),
            _PostPhoto(post: post),
          ],
          if (post.lastSeenText != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: FoundlyColors.ice,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: FoundlyColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: FoundlyColors.danger.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on,
                      size: 17,
                      color: FoundlyColors.danger,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.t('community_last_seen'),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: FoundlyColors.mutedText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          post.lastSeenText!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                        ),
                        if (post.lastSeenAt != null)
                          Text(
                            _when(post.lastSeenAt!),
                            style: const TextStyle(
                              fontSize: 11,
                              color: FoundlyColors.mutedText,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (post.hasCoordinates) ...[
            const SizedBox(height: 12),
            Stack(
              children: [
                FoundlyMap(
                  latitude: post.latitude!,
                  longitude: post.longitude!,
                  height: 150,
                  zoom: post.locationApproximate ? 14 : 16,
                  radiusMeters: post.locationApproximate ? 300 : null,
                ),
                PositionedDirectional(
                  start: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: FoundlyColors.danger,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          S.t('community_last_seen'),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: FoundlyColors.midnight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 8,
                  bottom: 8,
                  child: TextButton.icon(
                    onPressed: () => LocationService.instance.openDirections(
                      post.latitude!,
                      post.longitude!,
                    ),
                    icon: const Icon(Icons.directions_outlined, size: 14),
                    label: Text(
                      S.t('chat_directions'),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: FoundlyColors.electric,
                      minimumSize: const Size(0, 30),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (widget.isMine) ...[
            if (isActive && widget.onRecover != null) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.onRecover,
                  icon: const Icon(Icons.task_alt, size: 18),
                  label: Text(S.t('post_mark_recovered')),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    foregroundColor: FoundlyColors.success,
                    side: const BorderSide(color: FoundlyColors.success),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Expanded(
                  child: _OwnerAction(
                    icon: Icons.edit_outlined,
                    label: S.t('post_edit'),
                    color: FoundlyColors.electric,
                    background: FoundlyColors.mist,
                    onTap: widget.onEdit,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _OwnerAction(
                    icon: Icons.delete_outline,
                    label: S.t('post_delete'),
                    color: FoundlyColors.danger,
                    background: FoundlyColors.danger.withValues(alpha: 0.1),
                    onTap: widget.onDelete,
                  ),
                ),
              ],
            ),
          ] else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onSeen,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: Text(
                  post.seenCount > 0
                      ? '${S.t('community_seen_it')} · ${post.seenCount}'
                      : S.t('community_seen_it'),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  foregroundColor: FoundlyColors.electric,
                  side: const BorderSide(color: FoundlyColors.border),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _ago(DateTime created) {
    final diff = DateTime.now().difference(created);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  String _when(DateTime value) {
    final now = DateTime.now();
    final sameDay =
        value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
    final hh = value.hour.toString().padLeft(2, '0');
    final mm = value.minute.toString().padLeft(2, '0');
    if (sameDay) return 'Today $hh:$mm';
    return '${value.day}/${value.month} $hh:$mm';
  }
}

class _PostPhoto extends StatefulWidget {
  final CommunityPost post;

  const _PostPhoto({required this.post});

  @override
  State<_PostPhoto> createState() => _PostPhotoState();
}

class _PostPhotoState extends State<_PostPhoto> {
  Widget _image(CommunityPost post) {
    Widget fallback() => Container(
      height: 150,
      width: double.infinity,
      color: FoundlyColors.mist,
      child: const Icon(
        Icons.broken_image_outlined,
        color: FoundlyColors.mutedText,
      ),
    );

    if (post.photoPaths.isNotEmpty) {
      return StorageImage(
        path: post.photoPaths.first,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        loading: Container(
          height: 150,
          width: double.infinity,
          color: FoundlyColors.mist,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ),
        ),
        fallback: fallback(),
      );
    }

    if (post.photos.isNotEmpty) {
      return Image.memory(
        post.photos.first,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback(),
      );
    }

    return fallback();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          _image(post),
          if (post.photoCount > 1)
            PositionedDirectional(
              end: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+${post.photoCount - 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OwnerAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback? onTap;

  const _OwnerAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  State<_OwnerAction> createState() => _OwnerActionState();
}

class _OwnerActionState extends State<_OwnerAction> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: widget.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, size: 17, color: widget.color),
            const SizedBox(width: 7),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatefulWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  State<_Badge> createState() => _BadgeState();
}

class _BadgeState extends State<_Badge> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        widget.label,
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: Colors.white,
        ),
      ),
    );
  }
}
