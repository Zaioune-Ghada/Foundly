import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../chats/screens/chat_screen.dart';
import '../../tags/screens/tag_details_screen.dart';
import '../cubit/notifications_cubit.dart';
import '../models/app_notification.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsCubit _cubit = NotificationsCubit();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: AppBar(
        backgroundColor: FoundlyColors.ice,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: FoundlyColors.midnight,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          S.t('notifications'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: FoundlyColors.midnight,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune, color: FoundlyColors.midnight),
            onSelected: (v) {
              if (v == 'read') _cubit.markAllRead();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'read', child: Text('Mark all as read')),
            ],
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        bloc: _cubit,
        builder: (context, state) {
          if (state.error != null && state.items.isEmpty) {
            return const Center(child: Text('Could not load notifications'));
          }
          if (state.loading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = state.items;
          if (items.isEmpty) return _empty();

          final now = DateTime.now();
          final startOfToday = DateTime(now.year, now.month, now.day);
          final today = items
              .where((n) => !n.createdAt.isBefore(startOfToday))
              .toList();
          final earlier = items
              .where((n) => n.createdAt.isBefore(startOfToday))
              .toList();

          AppNotification? banner;
          for (final n in items) {
            if (n.type == 'scan' && !n.read) {
              banner = n;
              break;
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            children: [
              if (banner != null) _banner(context, banner),
              if (today.isNotEmpty) ...[
                _header('TODAY'),
                ...today.map((n) => _NotifTile(n: n)),
              ],
              if (earlier.isNotEmpty) ...[
                _header('EARLIER'),
                ...earlier.map((n) => _NotifTile(n: n)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _banner(BuildContext context, AppNotification n) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(context, n),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: FoundlyColors.border),
          ),
          child: Row(
            children: [
              Image.asset('assets/images/logo.png', width: 34, height: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title.isEmpty ? 'Your tag was scanned' : n.title,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: FoundlyColors.midnight,
                      ),
                    ),
                    const Text(
                      'A finder shared an approximate location. Tap to reply.',
                      style: TextStyle(
                        fontSize: 12,
                        color: FoundlyColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
        color: FoundlyColors.mutedText,
      ),
    ),
  );

  Widget _empty() => const Center(
    child: Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none, size: 55, color: Color(0xFF94A3B8)),
          SizedBox(height: 15),
          Text(
            'No notifications yet',
            style: TextStyle(
              color: FoundlyColors.midnight,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Scans, messages and rewards will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: FoundlyColors.mutedText, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

void _open(BuildContext context, AppNotification n) {
  AnalyticsService.instance.log('notification_opened', {'type': n.type});
  if (!n.read) NotificationService.instance.markRead(n.id);
  if (n.chatId.isNotEmpty) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(chatId: n.chatId)),
    );
    return;
  }
  if (n.tagId.isNotEmpty) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TagDetailsScreen(tagId: n.tagId)),
    );
    return;
  }
  if (n.link.isNotEmpty) {
    launchUrl(Uri.parse(n.link), mode: LaunchMode.externalApplication);
  }
}

String _time(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) {
    return '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }
  if (diff == 1) return 'Yesterday';
  if (diff < 7) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[d.weekday - 1];
  }
  return '${d.day}/${d.month}';
}

class _NotifTile extends StatelessWidget {
  final AppNotification n;
  const _NotifTile({required this.n});

  (IconData, Color) get _style {
    switch (n.type) {
      case 'scan':
        return (Icons.location_on, FoundlyColors.warning);
      case 'xp':
        return (Icons.bolt, FoundlyColors.success);
      case 'return_request':
        return (Icons.check_circle_outline, FoundlyColors.success);
      case 'order':
        return (Icons.inventory_2_outlined, FoundlyColors.royal);
      default:
        return (Icons.chat_bubble_outline, FoundlyColors.electric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style;
    final showMap = n.type == 'scan';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(context, n),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: n.read ? Colors.white : const Color(0xFFF0F6FF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: n.read ? FoundlyColors.border : const Color(0xFFBFD7FB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          n.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: FoundlyColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _time(n.createdAt),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                ],
              ),
              if (showMap) ...[
                const SizedBox(height: 10),
                Container(
                  height: 70,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: FoundlyColors.mist,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.map_outlined,
                        size: 54,
                        color: Color(0xFFB6D5F5),
                      ),
                      const Icon(
                        Icons.location_on,
                        color: FoundlyColors.electric,
                        size: 30,
                      ),
                      if (n.place.isNotEmpty)
                        Positioned(
                          bottom: 4,
                          child: Text(
                            n.place,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: FoundlyColors.midnight,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (n.link.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      AnalyticsService.instance.log('xp_claim_tapped');
                      launchUrl(
                        Uri.parse(n.link),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                    icon: const Icon(Icons.bolt, size: 17),
                    label: Text(S.t('notif_claim_xp')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: FoundlyColors.electric,
                      side: const BorderSide(color: FoundlyColors.border),
                      backgroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}