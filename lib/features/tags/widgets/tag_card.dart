import 'package:flutter/material.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/tag.dart';
import 'tag_status_pill.dart';

/// One card per tag. The first card is expanded like the design; the rest stay
/// collapsed until tapped.
class TagCard extends StatefulWidget {
  final Tag tag;
  final bool initiallyExpanded;
  final VoidCallback onOpenDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TagCard({
    super.key,
    required this.tag,
    this.initiallyExpanded = false,
    required this.onOpenDetails,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<TagCard> createState() => _TagCardState();
}

class _TagCardState extends State<TagCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final tag = widget.tag;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FoundlyColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: FoundlyColors.mist,
                      child: tag.photoBytes == null
                          ? Icon(
                              tag.category.icon,
                              color: FoundlyColors.electric,
                              size: 24,
                            )
                          : Image.memory(
                              tag.photoBytes!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    tag.category.icon,
                                    color: FoundlyColors.electric,
                                    size: 24,
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tag.itemName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${S.t('tag_id')}: ${tag.id}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: FoundlyColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TagStatusPill(status: tag.status),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: FoundlyColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                children: [
                  Row(
                    children: [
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
                              _scanLabel(tag),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: FoundlyColors.midnight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: widget.onOpenDetails,
                        icon: const Icon(Icons.map_outlined, size: 17),
                        label: Text(
                          S.t('tag_view_map'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: FoundlyColors.electric,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: widget.onOpenDetails,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.qr_code_2,
                            size: 18,
                            color: FoundlyColors.midnight,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            S.t('tag_qr_code'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: FoundlyColors.midnight,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            tag.id,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FoundlyColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.edit_outlined,
                          label: S.t('tag_edit'),
                          color: FoundlyColors.electric,
                          background: FoundlyColors.mist,
                          onTap: widget.onEdit,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.delete_outline,
                          label: S.t('tag_delete'),
                          color: FoundlyColors.danger,
                          background:
                              FoundlyColors.danger.withValues(alpha: 0.1),
                          onTap: widget.onDelete,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _scanLabel(Tag tag) {
    final scan = tag.lastScanAt;
    if (scan == null) return S.t('tag_no_scans');
    final now = DateTime.now();
    final sameDay = scan.year == now.year &&
        scan.month == now.month &&
        scan.day == now.day;
    final hh = scan.hour.toString().padLeft(2, '0');
    final mm = scan.minute.toString().padLeft(2, '0');
    if (sameDay) return 'Today $hh:$mm';
    return '${scan.day}/${scan.month} $hh:$mm';
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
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
