
import 'package:flutter/material.dart';

import '../services/finder_service.dart';

class FinderThankYouScreen extends StatelessWidget {
  final PublicFoundItem item;

  const FinderThankYouScreen({
    super.key,
    required this.item,
  });

  static const blue = Color(0xFF2F6BFF);
  static const navy = Color(0xFF1B2A49);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 520,
            ),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FF),
                          borderRadius:
                              BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.card_giftcard,
                          size: 40,
                          color: blue,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Thank you!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Helping someone get ${item.name} back '
                        'makes a real difference.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FF),
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              '+10 XP',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: blue,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'FINDER REWARD',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4D6),
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: const Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.orange,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Your reward is pending. '
                                'XP is credited only after the '
                                'owner confirms the return.',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Claim your XP',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Create a Foundly account to collect '
                        'your XP and exchange it for rewards '
                        'in the Store.',
                        style: TextStyle(
                          color: Colors.black54,
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _showDemoMessage(context);
                              },
                              icon: const Icon(
                                Icons.play_arrow,
                              ),
                              label: const Text(
                                'Google Play',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _showDemoMessage(context);
                              },
                              icon: const Icon(
                                Icons.phone_iphone,
                              ),
                              label: const Text(
                                'App Store',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: Colors.white,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your identity stays private. '
                          'You choose what to share with the owner.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context)
                        .popUntil((route) => route.isFirst);
                  },
                  child: const Text(
                    'Back to Foundly',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDemoMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'App store links will be connected later.',
        ),
      ),
    );
  }
}
