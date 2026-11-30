import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';

class FoundlyBottomNav extends StatelessWidget {
  final int currentIndex;

  /// Optional override. When null, the bar navigates by itself using go_router.
  final ValueChanged<int>? onTap;

  const FoundlyBottomNav({super.key, required this.currentIndex, this.onTap});

  /// Single place that decides where each tab goes.
  /// 0 Community, 1 My tags, 2 Scan portal, 3 Store, 4 Profile.
  static void goToTab(GoRouter router, int index) {
    switch (index) {
      case 0:
        router.go('/community');
        break;
      case 1:
        router.go('/tags');
        break;
      case 2:
        // Full-screen scanner with its own close button, so push (not go).
        router.push('/tags/scan');
        break;
      case 3:
        router.go('/store');
        break;
      case 4:
        router.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.people_outline, S.t('community')),
      (Icons.local_offer_outlined, S.t('my_tags')),
      (Icons.qr_code_scanner, S.t('scan_portal')),
      (Icons.shopping_bag_outlined, S.t('store')),
      (Icons.person, S.t('profile')),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: FoundlyColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (i) {
            final selected = i == currentIndex;

            return Expanded(
              child: InkWell(
                onTap: () {
                  if (selected) return;

                  if (onTap != null) {
                    onTap!(i);
                  } else {
                    goToTab(GoRouter.of(context), i);
                  }
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: selected
                        ? FoundlyColors.electric
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].$1,
                        size: 20,
                        color: selected
                            ? Colors.white
                            : FoundlyColors.mutedText,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        items[i].$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : FoundlyColors.mutedText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
