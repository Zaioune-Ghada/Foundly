import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/image_service.dart';
import '../theme/app_colors.dart';

/// Photo grid used by the tag and post forms: an empty drop-box when there are
/// no pictures, then square previews with a remove button and an add tile.
class PhotoPicker extends StatefulWidget {
  final List<Uint8List> images;
  final int maxImages;
  final ValueChanged<List<Uint8List>> onChanged;
  final String title;
  final String subtitle;

  const PhotoPicker({
    super.key,
    required this.images,
    required this.onChanged,
    this.maxImages = 3,
    this.title = '',
    this.subtitle = '',
  });

  @override
  State<PhotoPicker> createState() => _PhotoPickerState();
}

class _PhotoPickerState extends State<PhotoPicker> {
  bool _picking = false;

  Future<void> _add() async {
    if (_picking || widget.images.length >= widget.maxImages) return;

    setState(() => _picking = true);
    final bytes = await ImageService.pickFromSheet(context);

    if (!mounted) return;
    setState(() => _picking = false);

    if (bytes == null) return;
    widget.onChanged(<Uint8List>[...widget.images, bytes]);
  }

  void _remove(int index) {
    final next = <Uint8List>[...widget.images]..removeAt(index);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return InkWell(
        onTap: _add,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 108,
          decoration: BoxDecoration(
            color: FoundlyColors.mist.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FoundlyColors.electric, width: 1.4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_picking)
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                )
              else
                const Icon(
                  Icons.add_photo_alternate_outlined,
                  color: FoundlyColors.electric,
                  size: 28,
                ),
              const SizedBox(height: 6),
              Text(
                widget.title.isEmpty ? S.t('photo_add') : widget.title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.electric,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle.isEmpty
                    ? '${S.t('photo_up_to')} ${widget.maxImages}'
                    : widget.subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: FoundlyColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var index = 0; index < widget.images.length; index++)
          _Thumb(
            bytes: widget.images[index],
            onRemove: () => _remove(index),
          ),
        if (widget.images.length < widget.maxImages)
          InkWell(
            onTap: _add,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: FoundlyColors.mist.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: FoundlyColors.electric, width: 1.4),
              ),
              child: _picking
                  ? const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  : const Icon(
                      Icons.add_a_photo_outlined,
                      color: FoundlyColors.electric,
                      size: 24,
                    ),
            ),
          ),
      ],
    );
  }
}

class _Thumb extends StatefulWidget {
  final Uint8List bytes;
  final VoidCallback onRemove;

  const _Thumb({required this.bytes, required this.onRemove});

  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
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
              child: Image.memory(
                widget.bytes,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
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
              onTap: widget.onRemove,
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
