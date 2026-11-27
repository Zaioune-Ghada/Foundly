import 'package:flutter/material.dart';

// Colors used in the design
const Color navy = Color(0xFF0B1F6B);
const Color blue = Color(0xFF1F5FE0);
const Color pageBg = Color(0xFFF3F6FF);
const Color greyText = Color(0xFF6B7280);

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- Top bar (menu + bag) ----------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(Icons.menu, color: navy),
                          onPressed: () {
                            // TODO: open menu later
                          },
                        ),
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(
                            Icons.shopping_bag_outlined,
                            color: navy,
                          ),
                          onPressed: () {
                            // TODO: open cart later
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ---------- Title ----------
                  const Text(
                    'FOUNDLY STORE',
                    style: TextStyle(
                      color: blue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Protect what matters',
                    style: TextStyle(
                      color: navy,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ---------- Blue banner ----------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0B3FC4), Color(0xFF2F6BEA)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'START PROTECTING TODAY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'A tiny tag.\nA safer return.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Every tag connects to your private portal — no monthly subscription.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: navy,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                onPressed: () {
                                  // TODO: go to "How Foundly works" later
                                },
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'How Foundly works',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(Icons.chevron_right, size: 18),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Tag picture with the Foundly logo
                        Transform.rotate(
                          angle: 0.1,
                          child: Container(
                            width: 90,
                            height: 110,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/foundly_logo.png',
                                width: 70,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---------- Product cards ----------
                  const ProductCard(
                    icon: Icons.pets,
                    iconColor: Color(0xFF10B981),
                    iconBg: Color(0xFFE3F7EE),
                    badge: 'MOST LOVED',
                    badgeColor: navy,
                    title: 'Pet collar tag',
                    subtitle: 'Waterproof, light & adventure-ready',
                    price: '100 DZD',
                    xp: 'or 50 XP',
                  ),
                  const ProductCard(
                    icon: Icons.vpn_key,
                    iconColor: blue,
                    iconBg: Color(0xFFE3EDFF),
                    title: 'Keychain tag',
                    subtitle: 'For keys, bags, wallets & luggage',
                    price: '100 DZD',
                    xp: 'or 50 XP',
                  ),
                  const ProductCard(
                    icon: Icons.smartphone,
                    iconColor: Color(0xFF5B4BDB),
                    iconBg: Color(0xFFEAE8FF),
                    badge: 'NEW',
                    badgeColor: navy,
                    title: 'Phone sticker',
                    subtitle: 'Slim sticker, sticks under any case',
                    price: '100 DZD',
                    xp: 'or 50 XP',
                  ),
                  const ProductCard(
                    icon: Icons.layers,
                    iconColor: Color(0xFFF59E0B),
                    iconBg: Color(0xFFFFF0C2),
                    badge: 'SAVE 20%',
                    badgeColor: Color(0xFF10A37F),
                    title: 'Family pack (5 tags)',
                    subtitle: 'Mix and match tags for all valuables',
                    price: '400 DZD',
                    xp: 'or 200 XP',
                  ),

                  // ---------- Info box ----------
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF1FF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD3E0FA)),
                    ),
                    child: const Column(
                      children: [
                        InfoRow(
                          text: 'Fast delivery across 58 Wilayas in Algeria',
                        ),
                        SizedBox(height: 8),
                        InfoRow(
                          text: 'Pay on delivery or instantly with earned XP',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// One product card (used 4 times above)
class ProductCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String? badge; // optional small label on top
  final Color badgeColor;
  final String title;
  final String subtitle;
  final String price;
  final String xp;

  const ProductCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.badge,
    this.badgeColor = navy,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.xp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Icon box
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 14),

          // Texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: greyText, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        color: blue,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      xp,
                      style: const TextStyle(color: greyText, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Plus button (dead for now)
          InkWell(
            onTap: () {
              // TODO: add item to cart later
            },
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: navy,
              child: Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// One line with a green check + text (used in the info box)
class InfoRow extends StatelessWidget {
  final String text;
  const InfoRow({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Color(0xFF10A37F), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: navy,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
