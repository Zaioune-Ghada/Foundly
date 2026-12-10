import '../../auth/services/auth_service.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';

PreferredSizeWidget _subAppBar(
  BuildContext context,
  String title, {
  Widget? trailing,
}) {
  return AppBar(
    backgroundColor: FoundlyColors.ice,
    elevation: 0,
    centerTitle: false,
    leading: Padding(
      padding: const EdgeInsetsDirectional.only(start: 14, top: 8, bottom: 8),
      child: InkWell(
        onTap: () => context.pop(),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: FoundlyColors.border),
          ),
          child: const Icon(
            Icons.chevron_left,
            color: FoundlyColors.midnight,
            size: 22,
          ),
        ),
      ),
    ),
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: FoundlyColors.midnight,
      ),
    ),
    actions: trailing != null ? [trailing, const SizedBox(width: 14)] : null,
  );
}

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _camera = true;
  bool _location = true;
  bool _push = true;
  bool _showFirstName = false;
  bool _blockedVisible = true;

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4, right: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.3,
          color: FoundlyColors.mutedText,
        ),
      ),
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    ValueChanged<bool>? onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: FoundlyColors.mist,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: FoundlyColors.electric, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              activeThumbColor: Colors.white,
              activeTrackColor: FoundlyColors.electric,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: _subAppBar(context, S.t('privacy_security')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _sectionLabel(S.t('permissions')),
          _toggleTile(
            icon: Icons.camera_alt_outlined,
            title: S.t('camera'),
            subtitle: S.t('camera_sub'),
            value: _camera,
            onChanged: (v) => setState(() => _camera = v),
          ),
          _toggleTile(
            icon: Icons.location_on_outlined,
            title: S.t('location'),
            subtitle: S.t('location_sub'),
            value: _location,
            onChanged: (v) => setState(() => _location = v),
          ),
          _toggleTile(
            icon: Icons.notifications_none,
            title: S.t('push_notif'),
            subtitle: S.t('push_notif_sub'),
            value: _push,
            onChanged: (v) => setState(() => _push = v),
          ),
          _sectionLabel(S.t('your_identity')),
          _toggleTile(
            icon: Icons.visibility_outlined,
            title: S.t('show_first_name'),
            subtitle: S.t('show_first_name_sub'),
            value: _showFirstName,
            onChanged: (v) => setState(() => _showFirstName = v),
          ),
          _toggleTile(
            icon: Icons.lock_outline,
            title: S.t('hide_contact'),
            subtitle: S.t('hide_contact_sub'),
            value: true,
            onChanged: null,
          ),
          if (_blockedVisible) ...[
            _sectionLabel(S.t('blocked_users')),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: FoundlyColors.danger.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.block,
                    color: FoundlyColors.danger,
                    size: 18,
                  ),
                ),
                title: const Text(
                  'Anonymous member #4821',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Blocked 3 Nov',
                  style: TextStyle(fontSize: 11.5),
                ),
                trailing: TextButton(
                  onPressed: () => setState(() => _blockedVisible = false),
                  child: Text(
                    S.t('unblock'),
                    style: const TextStyle(
                      color: FoundlyColors.electric,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
          _sectionLabel(S.t('your_data')),
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: FoundlyColors.mist,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.download_outlined,
                  color: FoundlyColors.electric,
                  size: 20,
                ),
              ),
              title: Text(
                S.t('download_data'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Preparing your Foundly data archive...'),
                  ),
                );
              },
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: FoundlyColors.mist,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.insights_outlined,
                  color: FoundlyColors.electric,
                  size: 20,
                ),
              ),
              title: Text(
                S.t('usage_analytics'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                S.t('usage_analytics_sub'),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: FoundlyColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: FoundlyColors.danger,
                  size: 20,
                ),
              ),
              title: Text(
                S.t('delete_account'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: FoundlyColors.danger,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: FoundlyColors.danger,
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Account deletion request submitted.'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final orders = [
      (
        'FND-0042',
        'Pet collar tag, Keychain tag',
        'Today',
        '200 DZD',
        'REQUESTED',
        FoundlyColors.electric,
      ),
      (
        'FND-0031',
        'Phone sticker x 1',
        '2 Nov',
        '50 XP',
        'OUT FOR DELIVERY',
        FoundlyColors.warning,
      ),
      (
        'FND-0019',
        'Family pack · 5 tags',
        '18 Oct',
        '400 DZD',
        'DELIVERED',
        FoundlyColors.success,
      ),
    ];

    final filtered = orders.where((o) {
      if (_tab == 1) return o.$5 != 'DELIVERED';
      if (_tab == 2) return o.$5 == 'DELIVERED';
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: _subAppBar(context, S.t('order_history')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _tabPill(S.t('all'), 0),
                _tabPill(S.t('active'), 1),
                _tabPill(S.t('delivered'), 2),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...filtered.map(
            (o) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          o.$1,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.midnight,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: o.$6.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            o.$5,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: o.$6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      o.$2,
                      style: const TextStyle(
                        fontSize: 13,
                        color: FoundlyColors.midnight,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          o.$3,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: FoundlyColors.mutedText,
                          ),
                        ),
                        Text(
                          o.$4,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: FoundlyColors.electric,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FoundlyColors.mist,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  color: FoundlyColors.electric,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    S.t('delivery_note'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: FoundlyColors.midnight,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabPill(String label, int idx) {
    final selected = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? FoundlyColors.midnight
                  : FoundlyColors.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: _subAppBar(context, S.t('notifications')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Image.asset('assets/images/logo.png', width: 34, height: 34),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your tag "My phone" was scanned',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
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
          const SizedBox(height: 12),
          _notifTile(
            icon: Icons.location_on,
            color: FoundlyColors.warning,
            title: 'Tag scanned — My phone',
            subtitle: 'Bab Ezzouar tram stop · shared by the finder',
            time: '11:42',
          ),
          _notifTile(
            icon: Icons.chat_bubble_outline,
            color: FoundlyColors.electric,
            title: 'New message',
            subtitle: '"I’m near the tram stop now."',
            time: '11:44',
          ),
          _notifTile(
            icon: Icons.bolt,
            color: FoundlyColors.success,
            title: '+10 XP earned',
            subtitle: 'The owner confirmed your return of "Keys".',
            time: '09:02',
          ),
          _notifTile(
            icon: Icons.inventory_2_outlined,
            color: FoundlyColors.royal,
            title: 'Order confirmed',
            subtitle: 'Order FND-0042 is being prepared.',
            time: 'Mon',
          ),
        ],
      ),
    );
  }

  Widget _notifTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Text(
          time,
          style: const TextStyle(fontSize: 11, color: FoundlyColors.mutedText),
        ),
      ),
    );
  }
}

class FinderRewardScreen extends StatelessWidget {
  const FinderRewardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = AuthService.instance.currentUser?.xp ?? 0;
    final nextGoal = xp < 100 ? 100 : (xp < 300 ? 300 : 600);
    final nextTitle = xp < 100
        ? 'Helper'
        : (xp < 300 ? 'Guardian' : 'Champion');
    final remaining = (nextGoal - xp).clamp(0, 600);
    final progress = (xp / nextGoal).clamp(0.0, 1.0);
    final levels = [
      ('New protector', '0 XP', xp >= 0),
      ('Helper', '100 XP', xp >= 100),
      ('Guardian', '300 XP', xp >= 300),
      ('Champion', '600 XP', xp >= 600),
    ];

    return Scaffold(
      backgroundColor: FoundlyColors.ice,
      appBar: _subAppBar(context, S.t('finder_reward')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  FoundlyColors.midnight,
                  FoundlyColors.royal,
                  FoundlyColors.electric,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.t('your_balance'),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: FoundlyColors.sky,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$xp XP',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Icon(Icons.card_giftcard, color: Colors.white, size: 28),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    color: FoundlyColors.sky,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$remaining XP to $nextTitle',
                  style: TextStyle(fontSize: 11.5, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('levels'),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                      color: FoundlyColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...levels.map(
                    (lvl) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            lvl.$3 ? Icons.stars : Icons.star_border,
                            color: lvl.$3
                                ? FoundlyColors.electric
                                : FoundlyColors.mutedText,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              lvl.$1,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            lvl.$2,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: FoundlyColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.access_time,
                color: FoundlyColors.warning,
              ),
              title: const Text(
                '1 reward pending',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: FoundlyColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  S.t('awaiting_owner'),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: FoundlyColors.warning,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
