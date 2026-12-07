import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/services/notification_service.dart';
import '../theme/app_colors.dart';

class FoundlyNotificationsButton extends StatefulWidget {
  const FoundlyNotificationsButton({super.key});

  @override
  State<FoundlyNotificationsButton> createState() =>
      _FoundlyNotificationsButtonState();
}

class _FoundlyNotificationsButtonState
    extends State<FoundlyNotificationsButton> {
  late final Stream<int> _unread = NotificationService.instance.unreadCount();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.push('/notifications'),
      icon: StreamBuilder<int>(
        stream: _unread,
        builder: (context, snap) {
          final count = snap.data ?? 0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none,
                color: FoundlyColors.midnight,
              ),
              if (count > 0)
                PositionedDirectional(
                  end: -1,
                  top: -1,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: FoundlyColors.electric,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}