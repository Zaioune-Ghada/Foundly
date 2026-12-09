import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/models/app_user.dart';
import '../../../core/widgets/user_avatar.dart';

class ProfileInfo extends StatelessWidget {
  final AppUser user;
  final int tagsCount;
  final int returnsCount;
  final int ordersCount;

  const ProfileInfo({
    super.key,
    required this.user,
    this.tagsCount = 0,
    this.returnsCount = 0,
    this.ordersCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                FoundlyColors.midnight,
                FoundlyColors.royal,
                FoundlyColors.electric,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(
                    path: user.photoPath,
                    radius: 26,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.t('your_profile'),
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: FoundlyColors.sky,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.name.isEmpty ? 'Maria Ines Raheb' : user.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user.email,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.t('current_xp'),
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user.xp} XP',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_border,
                          size: 14,
                          color: FoundlyColors.electric,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          S.t('new_helper'),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.electric,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _statCard(
              Icons.local_offer_outlined,
              FoundlyColors.electric,
              '$tagsCount',
              S.t('tags'),
            ),
            const SizedBox(width: 10),
            _statCard(
              Icons.check,
              FoundlyColors.success,
              '$returnsCount',
              S.t('returns'),
            ),
            const SizedBox(width: 10),
            _statCard(
              Icons.inventory_2_outlined,
              FoundlyColors.warning,
              '$ordersCount',
              S.t('orders'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(IconData icon, Color color, String count, String label) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 6),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: FoundlyColors.midnight,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: FoundlyColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
