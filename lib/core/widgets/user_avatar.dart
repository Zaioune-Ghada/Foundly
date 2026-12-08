import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'storage_image.dart';

/// Circular profile picture with a fallback for missing or broken images.
///
/// [path] is the Supabase Storage path stored on the user document.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.path,
    this.radius = 24,
    this.backgroundColor,
  });

  final String? path;
  final double radius;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? FoundlyColors.mist,
      child: Icon(
        Icons.person_outline,
        color: FoundlyColors.electric,
        size: radius * 1.1,
      ),
    );

    final storagePath = path?.trim();
    if (storagePath == null || storagePath.isEmpty) return fallback;

    return ClipOval(
      child: StorageImage(
        path: storagePath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        loading: fallback,
        fallback: fallback,
      ),
    );
  }
}
