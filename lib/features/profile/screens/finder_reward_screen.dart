import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/services/auth_service.dart';
import '../../chats/services/chat_service.dart';

class FinderRewardScreen extends StatefulWidget {
  const FinderRewardScreen({super.key});

  @override
  State<FinderRewardScreen> createState() => _FinderRewardScreenState();
}

class _FinderRewardScreenState extends State<FinderRewardScreen> {
  late final Stream<int> _pending = ChatService.instance.pendingRewardsCount();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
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
              S.t('finder_reward'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: FoundlyColors.midnight,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _balanceCard(xp, remaining, nextTitle, progress),
              const SizedBox(height: 16),
              _levelsCard(levels),
              const SizedBox(height: 12),
              _howToCard(),
              const SizedBox(height: 12),
              StreamBuilder<int>(
                stream: _pending,
                builder: (context, snap) {
                  final n = snap.data ?? 0;
                  if (n == 0) return const SizedBox.shrink();
                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.access_time,
                        color: FoundlyColors.warning,
                      ),
                      title: Text(
                        '$n reward${n == 1 ? '' : 's'} pending',
                        style: const TextStyle(fontWeight: FontWeight.w700),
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
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _balanceCard(int xp, int remaining, String nextTitle, double progress) {
    return Container(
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
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const Icon(Icons.card_giftcard, color: Colors.white, size: 28),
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
            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _levelsCard(List<(String, String, bool)> levels) {
    return Card(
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
    );
  }

  Widget _howToCard() {
    Widget row(String sign, Color c, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              sign,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: c,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                color: FoundlyColors.midnight,
              ),
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.t('how_to_earn'),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
                color: FoundlyColors.mutedText,
              ),
            ),
            const SizedBox(height: 6),
            row('+', FoundlyColors.success,
                '${ChatService.rewardXp} XP when an owner confirms a return'),
            row('−', FoundlyColors.danger, '50 XP buys one tag in the Store'),
            row('!', FoundlyColors.warning,
                'Rewards are validated to prevent spam'),
          ],
        ),
      ),
    );
  }
}