import 'package:flutter/material.dart';

import '../services/supabase_storage_service.dart';
import '../theme/app_colors.dart';

/// Displays an image stored in the private Supabase `foundly-media` bucket.
///
/// Firestore only keeps the storage path. This widget turns that path into a
/// short-lived signed URL, caches it for the session, and shows a loading or
/// broken-image placeholder instead of throwing.
///
/// A legacy full URL (`http...`) is rendered as-is so documents written by
/// older builds keep working.
class StorageImage extends StatefulWidget {
  const StorageImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.loading,
    this.fallback,
  });

  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? loading;
  final Widget? fallback;

  @override
  State<StorageImage> createState() => _StorageImageState();
}

class _StorageImageState extends State<StorageImage> {
  /// Signed URLs are valid for one hour; refresh well before that.
  static const Duration _cacheTtl = Duration(minutes: 50);
  static final Map<String, _CachedUrl> _cache = <String, _CachedUrl>{};

  String? _url;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant StorageImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _url = null;
      _failed = false;
      _resolve();
    }
  }

  Future<void> _resolve() async {
    final raw = widget.path?.trim();
    if (raw == null || raw.isEmpty) {
      _failed = true;
      return;
    }

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      _url = raw;
      return;
    }

    final cached = _cache[raw];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      _url = cached.url;
      return;
    }

    await _fetch(raw);
  }

  Future<void> _fetch(String raw) async {
    try {
      final url = await SupabaseStorageService.instance.getFileUrl(raw);
      _cache[raw] = _CachedUrl(url, DateTime.now().add(_cacheTtl));
      if (!mounted) return;
      setState(() => _url = url);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallback =
        widget.fallback ??
        Container(
          width: widget.width,
          height: widget.height,
          color: FoundlyColors.mist,
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            color: FoundlyColors.mutedText,
          ),
        );

    final url = _url;
    if (_failed || url == null) {
      final placeholder =
          widget.loading ??
          Container(
            width: widget.width,
            height: widget.height,
            color: FoundlyColors.mist,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
          );
      return _failed ? fallback : placeholder;
    }

    return Image.network(
      url,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (context, error, stackTrace) => fallback,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return widget.loading ??
            Container(
              width: widget.width,
              height: widget.height,
              color: FoundlyColors.mist,
              alignment: Alignment.center,
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            );
      },
    );
  }
}

class _CachedUrl {
  const _CachedUrl(this.url, this.expiresAt);

  final String url;
  final DateTime expiresAt;
}
