import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

class FoundlyNotificationsButton extends StatelessWidget {
  const FoundlyNotificationsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.push('/notifications'),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none, color: FoundlyColors.midnight),
          PositionedDirectional(
            end: -1,
            top: -1,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: FoundlyColors.electric,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
