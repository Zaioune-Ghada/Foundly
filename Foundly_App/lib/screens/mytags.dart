import 'package:flutter/material.dart';

// We reuse the colors that are already defined in store.dart
import 'store.dart' show navy, blue, pageBg, greyText;

class MyTagsScreen extends StatelessWidget {
  const MyTagsScreen({super.key});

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
                  // ---------- Top bar (menu + title + Tag button) ----------
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: navy),
                        onPressed: () {
                          // TODO: open menu later
                        },
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'My tags',
                        style: TextStyle(
                          color: navy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/scan-to-link');
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'Tag',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ---------- Title ----------
                  const Text(
                    'My tags',
                    style: TextStyle(
                      color: navy,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Keep the things you love protected.',
                    style: TextStyle(color: greyText, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  // ---------- Level card ----------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0A2A8F), Color(0xFF1F4FD8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.bolt,
                                color: Color(0xFF5CC8FF),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'YOUR FOUNDLY LEVEL',
                                    style: TextStyle(
                                      color: Color(0xFF5CC8FF),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'New protector',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '0',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'XP',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Progress bar (almost empty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: const LinearProgressIndicator(
                            value: 0.04,
                            minHeight: 6,
                            backgroundColor: Colors.white24,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF8FD8FF),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Lvl 1',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Lvl 2',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              'Lvl 3',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              'Lvl 4',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---------- Tag cards ----------
                  // The first one is "open" (shows details), the others are closed
                  const TagCard(
                    icon: Icons.smartphone,
                    name: 'My phone',
                    tagId: 'TAG-MVUAAD6E',
                    badgeText: '+ PROTECTED',
                    badgeBg: Color(0xFFDDF5EA),
                    badgeColor: Color(0xFF10A37F),
                    showDetails: true,
                  ),
                  const TagCard(
                    icon: Icons.pets,
                    name: 'Kitty',
                    tagId: 'TAG-MVUA360',
                    badgeText: '● FOUND',
                    badgeBg: Color(0xFFFFF0C2),
                    badgeColor: Color(0xFFD98E04),
                  ),
                  const TagCard(
                    icon: Icons.backpack,
                    name: 'Backpack',
                    tagId: 'TAG-MVUAB172',
                    badgeText: '+ PROTECTED',
                    badgeBg: Color(0xFFDDF5EA),
                    badgeColor: Color(0xFF10A37F),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// One tag card (used 3 times above)
class TagCard extends StatelessWidget {
  final IconData icon;
  final String name;
  final String tagId;
  final String badgeText;
  final Color badgeBg;
  final Color badgeColor;
  final bool showDetails; // true = show last scan, QR code, Edit/Delete

  const TagCard({
    super.key,
    required this.icon,
    required this.name,
    required this.tagId,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeColor,
    this.showDetails = false,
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
      child: Column(
        children: [
          // ----- Header: icon + name + badge -----
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3EDFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: navy, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tag ID: $tagId',
                      style: const TextStyle(color: greyText, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // ----- Details (only for the open card) -----
          if (showDetails) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFE5E9F2)),
            const SizedBox(height: 14),

            // Last scan + View on map
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LAST SCAN',
                      style: TextStyle(
                        color: greyText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'No scans yet',
                      style: TextStyle(
                        color: navy,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    // TODO: open the map later
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.map_outlined, color: blue, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'View on map',
                        style: TextStyle(
                          color: blue,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // QR code row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.qr_code_2, color: navy, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'QR code',
                      style: TextStyle(color: navy, fontSize: 13),
                    ),
                  ],
                ),
                Text(
                  tagId,
                  style: const TextStyle(
                    color: greyText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Edit + Delete buttons (dead for now)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE3EDFF),
                      foregroundColor: blue,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      // TODO: edit the tag later
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text(
                      'Edit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFDE8E8),
                      foregroundColor: const Color(0xFFE5484D),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      // TODO: delete the tag later
                    },
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text(
                      'Delete',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
