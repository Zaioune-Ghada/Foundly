import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';

/// Picks images from the camera or the gallery.
///
/// Images are returned as raw bytes so the same code works on mobile, desktop
/// and web. When Firebase Storage lands, these bytes are what gets uploaded and
/// the tag/post will store the download URL instead.
class ImageService {
  ImageService._();

  static final ImagePicker _picker = ImagePicker();

  /// Opens the camera / gallery sheet and returns the picked image bytes.
  static Future<Uint8List?> pickFromSheet(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: FoundlyColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: FoundlyColors.electric,
              ),
              title: Text(
                S.t('photo_camera'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: FoundlyColors.electric,
              ),
              title: Text(
                S.t('photo_gallery'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return null;
    return pick(source);
  }

  /// Picks one image and returns its bytes, or null if cancelled / failed.
  static Future<Uint8List?> pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 82,
      );
      if (file == null) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }
}
