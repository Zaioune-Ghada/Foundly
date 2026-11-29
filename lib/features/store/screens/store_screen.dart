import 'package:flutter/material.dart';

import '../services/store_service.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';
import 'checkout_screen.dart';

import '../../../core/widgets/foundly_drawer.dart';
import '../../../core/widgets/foundly_bottom_nav.dart';

import '../../auth/models/app_user.dart';
import '../../auth/services/auth_service.dart';
import '../../profile/screens/profile_screen.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  static const Color blue = Color(0xFF0A5BF0);
  static const Color navy = Color(0xFF011C6D);
  static const Color background = Color(0xFFF4F8FE);

  @override
  Widget build(BuildContext context) {
    final service = StoreService.instance;

    final user = AuthService.instance.currentUser ??
        const AppUser(
          id: 'usr_demo_01',
          name: 'Foundly User',
          username: '@user',
          email: 'user@foundly.com',
          xp: 0,
        );

    return Scaffold(
      backgroundColor: background,

      // ==================== APP BAR ====================
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: navy),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text(
          'foundly',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: navy,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_active_outlined,
              color: blue,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications coming soon!'),
                ),
              );
            },
          ),

          // CART
          AnimatedBuilder(
            animation: service,
            builder: (context, _) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  );
                },
                icon: Badge(
                  label: Text('${service.cartCount}'),
                  isLabelVisible: service.cartCount > 0,
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: navy,
                  ),
                ),
              );
            },
          ),

          const SizedBox(width: 8),
        ],
      ),

      // ==================== DRAWER ====================
      drawer: FoundlyDrawer(
        user: user,
        selectedIndex: 3,
        onNavigate: (index) {
          if (index == 4) {
            // Navigate to Profile
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          } else if (index == 3) {
            // Already on Store
          } else {
            // Other screens are not connected here yet
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${_navigationLabel(index)} is not connected yet.',
                ),
              ),
            );
          }
        },
      ),

      // ==================== BODY ====================
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FOUNDLY STORE',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.w900,
                color: blue,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Protect what matters',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),

            const SizedBox(height: 20),

            // ==================== HERO BANNER ====================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF011C6D),
                    Color(0xFF0A5BF0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'START PROTECTING TODAY',
                    style: TextStyle(
                      color: Color(0xFF9CCBFF),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'A tiny tag.\nA safer return.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Every tag opens a private return portal '
                    '— no app needed for finders.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      const Icon(
                        Icons.qr_code_2_rounded,
                        color: Colors.white,
                        size: 38,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _showHowItWorks(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white54,
                            ),
                          ),
                          child: const Text('How Foundly works'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ==================== PRODUCTS TITLE ====================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Shop tags',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: navy,
                  ),
                ),

                Text(
                  '${service.products.length} products',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ==================== PRODUCT LIST ====================
            ...service.products.map((product) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ProductCard(
                  product: product,

                  // Open product details
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailsScreen(
                          product: product,
                        ),
                      ),
                    );
                  },

                  // Add product to cart
                  onAdd: () {
                    service.addToCart(product);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${product.name} added to cart',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              );
            }),

            const SizedBox(height: 10),

            // ==================== PRIVACY NOTICE ====================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    color: blue,
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Your privacy matters. Finder portals never '
                      'expose your phone number.',
                      style: TextStyle(
                        color: navy,
                        fontSize: 12,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // ==================== SHARED BOTTOM NAV ====================
      bottomNavigationBar: FoundlyBottomNav(
        currentIndex: 3,
        onTap: (index) {
          if (index == 4) {
            // Navigate to Profile
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          } else if (index == 3) {
            // Already on Store
          } else {
            // Other screens are not connected here yet
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${_navigationLabel(index)} is not connected yet.',
                ),
              ),
            );
          }
        },
      ),
    );
  }

  // ==================== NAVIGATION LABELS ====================
  String _navigationLabel(int index) {
    switch (index) {
      case 0:
        return 'Community';
      case 1:
        return 'My Tags';
      case 2:
        return 'Scan Portal';
      case 3:
        return 'Store';
      case 4:
        return 'Profile';
      default:
        return 'Page';
    }
  }

  // ==================== HOW FOUNDLY WORKS ====================
  void _showHowItWorks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How Foundly works',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: navy,
                ),
              ),

              const SizedBox(height: 20),

              _step(
                Icons.shopping_bag_outlined,
                'Get a tag',
                'Buy a QR tag from the Store.',
              ),

              _step(
                Icons.qr_code,
                'Link your item',
                'Attach a tag to the item you want to protect.',
              ),

              _step(
                Icons.phone_android,
                'Someone finds it',
                'The finder scans it with their phone camera.',
              ),

              _step(
                Icons.chat_outlined,
                'Get it back',
                'Communicate privately through Foundly.',
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== HOW IT WORKS STEP ====================
  Widget _step(
    IconData icon,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE8F3FF),
            child: Icon(icon, color: blue),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}