import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/image_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/foundly_map.dart';
import '../../../core/widgets/storage_image.dart';
import '../../auth/services/auth_service.dart';
import '../models/tag.dart';
import '../models/tag_enums.dart';
import '../services/qr_service.dart';
import '../services/scan_service.dart';
import '../services/tag_service.dart';
import '../widgets/tag_status_pill.dart';

class TagDetailsScreen extends StatefulWidget {
  final String tagId;
  const TagDetailsScreen({super.key, required this.tagId});

  @override
  State<TagDetailsScreen> createState() => _TagDetailsScreenState();
}

class _TagDetailsScreenState extends State<TagDetailsScreen> {
  bool _savingQr = false;
  Tag? _fallback;

  @override
  void initState() {
    super.initState();
    AuthService.instance.addListener(_onAuth);
    _onAuth();
    // Deep links (scan notifications) can open this screen before the owner's
    // tag list has streamed in, so resolve the tag directly in that case.
    if (TagService.instance.byId(widget.tagId) == null) {
      TagService.instance.fetchById(widget.tagId).then((tag) {
        if (mounted && tag != null) setState(() => _fallback = tag);
      });
    }
  }

  void _onAuth() {
    final uid = AuthService.instance.currentUserId;
    if (uid != null && uid.isNotEmpty) TagService.instance.tagsFor(uid);
  }

  @override
  void dispose() {
    AuthService.instance.removeListener(_onAuth);
    super.dispose();
  }

  Future<void> _saveQr(Tag tag) async {
    if (_savingQr) return;
    setState(() => _savingQr = true);
    try {
      final painter = QrPainter(
        data: QrService.finderUrl(tag.id),
        version: QrVersions.auto,
        gapless: true,
        color: FoundlyColors.midnight,
        emptyColor: Colors.white,
      );
      final data = await painter.toImageData(1024);
      if (data == null) throw StateError('qr_render_failed');

      await FileSaver.instance.saveFile(
        name: 'foundly-${tag.id}',
        bytes: data.buffer.asUint8List(),
        fileExtension: 'png',
        mimeType: MimeType.png,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('tag_saved_qr'))));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('common_error'))));
    } finally {
      if (mounted) setState(() => _savingQr = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TagService.instance,
      builder: (context, _) {
        final tag = TagService.instance.byId(widget.tagId) ?? _fallback;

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
              tag?.itemName ?? S.t('my_tags'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: FoundlyColors.midnight,
              ),
            ),
          ),
          body: tag == null
              ? Center(
                  child: Text(
                    S.t('tag_not_found'),
                    style: const TextStyle(color: FoundlyColors.mutedText),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    _QrCard(tag: tag),
                    const SizedBox(height: 14),
                    _StatusSelector(tag: tag),
                    const SizedBox(height: 14),
                    _LastScanCard(tag: tag),
                    const SizedBox(height: 14),
                    _ScanHistoryCard(tag: tag),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: QrService.finderUrl(tag.id)),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(S.t('tag_link_copied'))),
                        );
                      },
                      icon: const Icon(Icons.link, size: 18),
                      label: Text(S.t('tag_preview_page')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: FoundlyColors.electric,
                        side: const BorderSide(color: FoundlyColors.electric),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: S.t('tag_save_qr'),
                      isSecondary: true,
                      isLoading: _savingQr,
                      onPressed: () => _saveQr(tag),
                    ),
                    const SizedBox(height: 22),
                    TextButton.icon(
                      onPressed: () => _confirmDelete(context, tag),
                      icon: const Icon(Icons.link_off, size: 18),
                      label: Text(S.t('tag_disable_unlink')),
                      style: TextButton.styleFrom(
                        foregroundColor: FoundlyColors.danger,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Tag tag) async {
    final router = GoRouter.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('tag_delete_confirm')),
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
      router.pop();
    }
  }
}

class _QrCard extends StatefulWidget {
  final Tag tag;
  const _QrCard({required this.tag});

  @override
  State<_QrCard> createState() => _QrCardState();
}

class _QrCardState extends State<_QrCard> {
  bool _uploading = false;

  Future<void> _pickPhoto() async {
    if (_uploading) return;
    final bytes = await ImageService.pickFromSheet(context);
    if (bytes == null) return;

    setState(() => _uploading = true);
    try {
      await TagService.instance.setPhoto(widget.tag.id, bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('common_error'))));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget? _photo(Tag tag) {
    Widget fallback() => Container(
      height: 120,
      color: FoundlyColors.mist,
      child: const Icon(
        Icons.broken_image_outlined,
        color: FoundlyColors.mutedText,
      ),
    );

    if (tag.photoBytes != null) {
      return Image.memory(
        tag.photoBytes!,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback(),
      );
    }

    if (tag.photoPath != null && tag.photoPath!.isNotEmpty) {
      return StorageImage(
        path: tag.photoPath,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        loading: Container(
          height: 180,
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

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tag = widget.tag;
    final photo = _photo(tag);
    final hasPhoto = photo != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoundlyColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tag.itemName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: FoundlyColors.midnight,
                  ),
                ),
              ),
              TagStatusPill(status: tag.status),
            ],
          ),
          const SizedBox(height: 14),
          if (photo != null) ...[
            ClipRRect(borderRadius: BorderRadius.circular(16), child: photo),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _uploading ? null : _pickPhoto,
              icon: _uploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : Icon(
                      hasPhoto
                          ? Icons.photo_camera_outlined
                          : Icons.add_photo_alternate_outlined,
                      size: 18,
                    ),
              label: Text(
                hasPhoto ? S.t('tag_photo_change') : S.t('tag_photo_add'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                foregroundColor: FoundlyColors.electric,
                side: const BorderSide(color: FoundlyColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: FoundlyColors.border),
            ),
            child: QrImageView(
              data: QrService.finderUrl(tag.id),
              version: QrVersions.auto,
              size: 180,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: FoundlyColors.midnight,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: FoundlyColors.midnight,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tag.id,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: FoundlyColors.midnight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            S.t('tag_scan_opens'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: FoundlyColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSelector extends StatefulWidget {
  final Tag tag;
  const _StatusSelector({required this.tag});

  @override
  State<_StatusSelector> createState() => _StatusSelectorState();
}

class _StatusSelectorState extends State<_StatusSelector> {
  @override
  Widget build(BuildContext context) {
    const options = [TagStatus.protected, TagStatus.lost, TagStatus.recovered];
    final tag = widget.tag;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FoundlyColors.mist,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((status) {
          final selected = tag.status == status;
          return Expanded(
            child: GestureDetector(
              onTap: () => TagService.instance.updateStatus(tag.id, status),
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
                    fontSize: 11.5,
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

class _LastScanCard extends StatefulWidget {
  final Tag tag;
  const _LastScanCard({required this.tag});

  @override
  State<_LastScanCard> createState() => _LastScanCardState();
}

class _LastScanCardState extends State<_LastScanCard> {
  @override
  Widget build(BuildContext context) {
    final tag = widget.tag;
    final scan = tag.lastScanAt;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoundlyColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: FoundlyColors.electric,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.t('tag_last_scan'),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: FoundlyColors.mutedText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  scan == null
                      ? S.t('tag_no_scans')
                      : _format(scan, tag.lastScanPlace),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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

  String _format(DateTime scan, String? place) {
    final hh = scan.hour.toString().padLeft(2, '0');
    final mm = scan.minute.toString().padLeft(2, '0');
    final base = '${scan.day}/${scan.month} $hh:$mm';
    return place == null || place.isEmpty ? base : '$base · $place';
  }
}

class _ScanHistoryCard extends StatefulWidget {
  final Tag tag;
  const _ScanHistoryCard({required this.tag});

  @override
  State<_ScanHistoryCard> createState() => _ScanHistoryCardState();
}

class _ScanHistoryCardState extends State<_ScanHistoryCard> {
  late final Stream<List<ItemScan>> _stream =
      ScanService.instance.streamForOwner(widget.tag.id);

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: FoundlyColors.mist,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.history,
                  color: FoundlyColors.electric,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                S.t('tag_scan_history'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.midnight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<ItemScan>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final scans = snapshot.data ?? const <ItemScan>[];
              if (scans.isEmpty) {
                return Text(
                  S.t('tag_scan_history_empty'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: FoundlyColors.mutedText,
                  ),
                );
              }
              return Column(
                children: [
                  for (final scan in scans) _row(scan),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _row(ItemScan scan) {
    final when = scan.createdAt;
    final time = when == null
        ? '—'
        : '${when.day}/${when.month} '
              '${when.hour.toString().padLeft(2, '0')}:'
              '${when.minute.toString().padLeft(2, '0')}';
    final device = scan.platform.isEmpty ? '' : ' · ${scan.platform}';

    return InkWell(
      onTap: () => _showDetails(scan),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: FoundlyColors.electric,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$time$device',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        scan.hasLocation
                            ? Icons.location_on_outlined
                            : Icons.location_off_outlined,
                        size: 11,
                        color: FoundlyColors.mutedText,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          scan.hasLocation
                              ? S.t('tag_scan_location_notifications')
                              : S.t('tag_scan_no_location'),
                          style: const TextStyle(
                            fontSize: 10,
                            color: FoundlyColors.mutedText,
                          ),
                        ),
                      ),
                      Text(
                        S.t('tag_scan_details'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: FoundlyColors.electric,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDetails(ItemScan scan) {
    final when = scan.createdAt;
    final time = when == null
        ? S.t('tag_scan_unknown')
        : '${when.day}/${when.month}/${when.year} '
              '${when.hour.toString().padLeft(2, '0')}:'
              '${when.minute.toString().padLeft(2, '0')}';

    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        title: Text(S.t('tag_scan_details')),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (scan.hasLocation) ...[
                  FoundlyMap(
                    latitude: scan.latitude!,
                    longitude: scan.longitude!,
                    height: 200,
                    zoom: 16,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: () =>
                          LocationService.instance.openDirections(
                            scan.latitude!,
                            scan.longitude!,
                          ),
                      icon: const Icon(Icons.directions_outlined, size: 16),
                      label: Text(S.t('chat_directions')),
                    ),
                  ),
                ],
                _detailRow(S.t('tag_scan_time'), time),
                _detailRow(
                  S.t('tag_scan_device'),
                  scan.platform.isEmpty
                      ? S.t('tag_scan_unknown')
                      : scan.platform,
                ),
                if (scan.browser.isNotEmpty)
                  _detailRow(S.t('tag_scan_browser'), scan.browser),
                if (scan.os.isNotEmpty)
                  _detailRow(S.t('tag_scan_os'), scan.os),
                if (scan.screen.isNotEmpty)
                  _detailRow(S.t('tag_scan_screen'), scan.screen),
                _detailRow(
                  S.t('tag_scan_language'),
                  scan.language.isEmpty
                      ? S.t('tag_scan_unknown')
                      : scan.language,
                ),
                _detailRow(
                  S.t('tag_scan_timezone'),
                  scan.timezone.isEmpty
                      ? S.t('tag_scan_unknown')
                      : scan.timezone,
                ),
                if (scan.finderId.isNotEmpty)
                  _detailRow(
                    S.t('tag_scan_anonymous_id'),
                    '#${_shortId(scan.finderId)}',
                  ),
                const SizedBox(height: 8),
                Text(
                  S.t('tag_scan_identity_note'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: FoundlyColors.mutedText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  S.t('tag_scan_ip_note'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: FoundlyColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.t('common_close')),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: FoundlyColors.mutedText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                color: FoundlyColors.midnight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _shortId(String id) =>
      id.length <= 8 ? id : id.substring(0, 8);
}
