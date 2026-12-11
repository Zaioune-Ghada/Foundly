import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/foundly_map.dart';
import '../../../core/widgets/photo_picker.dart';
import '../../../core/widgets/storage_image.dart';
import '../../auth/services/auth_service.dart';
import '../../tags/models/tag.dart';
import '../../tags/models/tag_enums.dart';
import '../../tags/services/tag_service.dart';
import '../models/community_post.dart';
import '../models/post_enums.dart';
import '../services/community_service.dart';

/// Creates a lost-item report, or edits one when [initialPost] is passed.
class CreatePostScreen extends StatefulWidget {
  final CommunityPost? initialPost;

  const CreatePostScreen({super.key, this.initialPost});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.initialPost?.title ?? '',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.initialPost?.description ?? '');
  late final TextEditingController _lastSeenController = TextEditingController(
    text: widget.initialPost?.lastSeenText ?? '',
  );

  late PostCategory _category =
      widget.initialPost?.category ?? PostCategory.keys;

  /// New pictures picked in this session (uploaded on save).
  List<Uint8List> _photos = <Uint8List>[];

  /// Pictures already stored in Supabase Storage. Removing one here deletes
  /// it when the post is saved.
  late final List<String> _existingPhotoPaths = List<String>.from(
    widget.initialPost?.photoPaths ?? const <String>[],
  );

  String? _tagId;
  TagStatus _tagStatus = TagStatus.lost;
  double? _latitude;
  double? _longitude;
  bool _locationApproximate = false;
  bool _locating = false;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.initialPost != null;

  @override
  void initState() {
    super.initState();
    _latitude = widget.initialPost?.latitude;
    _longitude = widget.initialPost?.longitude;
    _locationApproximate =
        widget.initialPost?.locationApproximate ?? false;
    final linkedId = widget.initialPost?.tagId;
    if (linkedId != null) {
      _tagId = linkedId;
      final tag = TagService.instance.byId(linkedId);
      if (tag != null && tag.status != TagStatus.protected) {
        _tagStatus = tag.status;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _lastSeenController.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    final location = await LocationService.instance.current();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (location != null) {
        _latitude = location.latitude;
        _longitude = location.longitude;
      }
    });
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('scan_location_error'))),
      );
    }
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty) {
      setState(() => _error = S.t('common_required'));
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ownerId = AuthService.instance.currentUserId ?? 'usr_demo_01';

    try {
      if (_isEditing) {
        await CommunityService.instance.updatePost(
          postId: widget.initialPost!.id,
          title: _titleController.text,
          description: _descriptionController.text,
          category: _category,
          lastSeenText: _lastSeenController.text,
          lastSeenAt: widget.initialPost!.lastSeenAt ?? DateTime.now(),
          latitude: _latitude,
          longitude: _longitude,
          locationApproximate: _locationApproximate,
          photos: _photos,
          keepPhotoPaths: _existingPhotoPaths,
          tagId: _tagId,
        );
      } else {
        await CommunityService.instance.addPost(
          userId: ownerId,
          title: _titleController.text,
          description: _descriptionController.text,
          category: _category,
          lastSeenText: _lastSeenController.text,
          lastSeenAt: DateTime.now(),
          latitude: _latitude,
          longitude: _longitude,
          locationApproximate: _locationApproximate,
          photos: _photos,
          tagId: _tagId,
        );
      }

      AnalyticsService.instance.log(
        _isEditing ? 'post_updated' : 'post_created',
        {'category': _category.name, 'tagged': _tagId != null},
      );

      // A report linked to a tag keeps the tag status in sync automatically.
      if (_tagId != null) {
        await TagService.instance.updateStatus(_tagId!, _tagStatus);
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(S.t(_isEditing ? 'post_updated' : 'post_published')),
        ),
      );
      router.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = S.t('common_error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ownerId = AuthService.instance.currentUserId ?? 'usr_demo_01';
    final myTags = TagService.instance.tagsFor(ownerId);
    final linkedTag = _tagId == null ? null : TagService.instance.byId(_tagId!);

    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: AppBar(
        backgroundColor: FoundlyColors.ice,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left, size: 26),
        ),
        title: Text(
          S.t(_isEditing ? 'post_edit_title' : 'post_title'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: FoundlyColors.midnight,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _label(S.t('post_category')),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in PostCategory.values) ...[
                  _CategoryChip(
                    category: category,
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_existingPhotoPaths.isNotEmpty) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < _existingPhotoPaths.length; i++)
                  _ExistingPhoto(
                    url: _existingPhotoPaths[i],
                    onRemove: () =>
                        setState(() => _existingPhotoPaths.removeAt(i)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          if (_existingPhotoPaths.length < 3)
            PhotoPicker(
              images: _photos,
              maxImages: 3 - _existingPhotoPaths.length,
              title: S.t('post_add_photos'),
              subtitle: S.t('post_add_photos_sub'),
              onChanged: (images) => setState(() => _photos = images),
            ),
          const SizedBox(height: 18),
          _label(S.t('post_field_title')),
          const SizedBox(height: 6),
          TextField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: S.t('post_field_title_hint')),
          ),
          const SizedBox(height: 16),
          _label(S.t('post_description')),
          const SizedBox(height: 6),
          TextField(
            controller: _descriptionController,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: S.t('post_description_hint')),
          ),
          const SizedBox(height: 16),
          _label(S.t('post_my_tags')),
          const SizedBox(height: 8),
          if (myTags.isEmpty)
            Text(
              S.t('post_no_tags'),
              style: const TextStyle(
                fontSize: 12,
                color: FoundlyColors.mutedText,
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _TagChip(
                    label: S.t('post_no_tag'),
                    selected: _tagId == null,
                    onTap: () => setState(() => _tagId = null),
                  ),
                  for (final tag in myTags) ...[
                    const SizedBox(width: 8),
                    _TagChip(
                      label: tag.itemName,
                      icon: tag.category.icon,
                      selected: _tagId == tag.id,
                      onTap: () => setState(() {
                        _tagId = tag.id;
                        _tagStatus = tag.status == TagStatus.protected
                            ? TagStatus.lost
                            : tag.status;
                      }),
                    ),
                  ],
                ],
              ),
            ),
          if (linkedTag != null) ...[
            const SizedBox(height: 10),
            _LinkedTagCard(tag: linkedTag),
            const SizedBox(height: 8),
            _TagStatusSelector(
              status: _tagStatus,
              onChanged: (status) => setState(() => _tagStatus = status),
            ),
            const SizedBox(height: 6),
            Text(
              S.t('post_tag_hint'),
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: FoundlyColors.mutedText,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _label(S.t('post_last_seen')),
          const SizedBox(height: 8),
          _MapPreview(
            latitude: _latitude,
            longitude: _longitude,
            approximate: _locationApproximate,
            locating: _locating,
            onUseLocation: _useMyLocation,
            onPoint: (point) => setState(() {
              _latitude = point.latitude;
              _longitude = point.longitude;
            }),
            onApproximate: (value) =>
                setState(() => _locationApproximate = value),
            onClear: () => setState(() {
              _latitude = null;
              _longitude = null;
              _locationApproximate = false;
            }),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _lastSeenController,
            decoration: InputDecoration(
              hintText: S.t('post_last_seen_hint'),
              prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: FoundlyColors.electric,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    S.t('post_privacy'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: FoundlyColors.danger,
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: S.t(_isEditing ? 'post_save' : 'post_publish'),
            isLoading: _saving,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.6,
      color: FoundlyColors.midnight,
    ),
  );
}

class _CategoryChip extends StatefulWidget {
  final PostCategory category;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip> {
  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final category = widget.category;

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
            Icon(
              category.icon,
              size: 16,
              color: selected ? Colors.white : FoundlyColors.midnight,
            ),
            const SizedBox(width: 6),
            Text(
              S.t(category.labelKey),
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

class _TagChip extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _TagChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  State<_TagChip> createState() => _TagChipState();
}

class _TagChipState extends State<_TagChip> {
  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? FoundlyColors.electric : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? FoundlyColors.electric : FoundlyColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                size: 15,
                color: selected ? Colors.white : FoundlyColors.midnight,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 12,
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

class _LinkedTagCard extends StatefulWidget {
  final Tag tag;

  const _LinkedTagCard({required this.tag});

  @override
  State<_LinkedTagCard> createState() => _LinkedTagCardState();
}

class _LinkedTagCardState extends State<_LinkedTagCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: FoundlyColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.qr_code_2,
              size: 20,
              color: FoundlyColors.electric,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.t('post_tag_linked'),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: FoundlyColors.mutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.tag.id,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: FoundlyColors.midnight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TagStatusSelector extends StatefulWidget {
  final TagStatus status;
  final ValueChanged<TagStatus> onChanged;

  const _TagStatusSelector({required this.status, required this.onChanged});

  @override
  State<_TagStatusSelector> createState() => _TagStatusSelectorState();
}

class _TagStatusSelectorState extends State<_TagStatusSelector> {
  static const List<TagStatus> _options = <TagStatus>[
    TagStatus.lost,
    TagStatus.recovered,
    TagStatus.protected,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FoundlyColors.mist,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: _options.map((status) {
          final selected = widget.status == status;
          return Expanded(
            child: GestureDetector(
              onTap: () => widget.onChanged(status),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: Text(
                  S.t(status.labelKey),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? status.color : FoundlyColors.mutedText,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  static const LatLng _defaultCenter = LatLng(36.7538, 3.0588);

  final double? latitude;
  final double? longitude;
  final bool approximate;
  final bool locating;
  final VoidCallback onUseLocation;
  final ValueChanged<LatLng> onPoint;
  final ValueChanged<bool> onApproximate;
  final VoidCallback onClear;

  const _MapPreview({
    required this.latitude,
    required this.longitude,
    required this.approximate,
    required this.locating,
    required this.onUseLocation,
    required this.onPoint,
    required this.onApproximate,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasPin = latitude != null && longitude != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: FoundlyMap(
                  latitude: latitude ?? _defaultCenter.latitude,
                  longitude: longitude ?? _defaultCenter.longitude,
                  height: 200,
                  zoom: hasPin ? (approximate ? 14 : 16) : 13,
                  radiusMeters: approximate && hasPin ? 300 : null,
                  showMarker: hasPin,
                  interactive: true,
                  onTap: onPoint,
                  borderRadius: BorderRadius.zero,
                ),
              ),
              PositionedDirectional(
                start: 10,
                top: 10,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      hasPin
                          ? S.t('post_map_tap_hint')
                          : S.t('post_map_empty'),
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: FoundlyColors.midnight,
                      ),
                    ),
                  ),
                ),
              ),
              if (hasPin)
                PositionedDirectional(
                  start: 6,
                  bottom: 6,
                  child: IconButton(
                    onPressed: onClear,
                    icon: const Icon(Icons.close, size: 16),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: FoundlyColors.danger,
                      minimumSize: const Size(28, 28),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              PositionedDirectional(
                top: 10,
                end: 10,
                child: TextButton.icon(
                  onPressed: locating ? null : onUseLocation,
                  icon: locating
                      ? const SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 15),
                  label: Text(
                    S.t('post_use_location'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: FoundlyColors.electric,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasPin) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 6, 4),
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.blur_on,
                  size: 18,
                  color: FoundlyColors.electric,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.t('post_approximate'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: FoundlyColors.midnight,
                        ),
                      ),
                      Text(
                        S.t('post_approximate_sub'),
                        style: const TextStyle(
                          fontSize: 10,
                          color: FoundlyColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: approximate,
                  onChanged: onApproximate,
                  activeThumbColor: FoundlyColors.electric,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ExistingPhoto extends StatelessWidget {
  final String url;
  final VoidCallback onRemove;

  const _ExistingPhoto({required this.url, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: StorageImage(
                path: url,
                fit: BoxFit.cover,
                fallback: Container(
                  color: FoundlyColors.mist,
                  child: const Icon(
                    Icons.broken_image_outlined,
                    color: FoundlyColors.mutedText,
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: InkWell(
              onTap: onRemove,
              customBorder: const CircleBorder(),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
