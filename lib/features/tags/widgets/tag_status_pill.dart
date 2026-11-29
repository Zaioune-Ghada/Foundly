import 'package:flutter/material.dart';
import '../../../core/l10n/app_strings.dart';
import '../models/tag_enums.dart';

class TagStatusPill extends StatefulWidget {
  final TagStatus status;
  const TagStatusPill({super.key, required this.status});

  @override
  State<TagStatusPill> createState() => _TagStatusPillState();
}

class _TagStatusPillState extends State<TagStatusPill> {
  @override
  Widget build(BuildContext context) {
    final status = widget.status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            S.t(status.labelKey),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}
