import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class _Report {
  final String title;
  final String category;
  final String posted;
  final String place;
  final String when;
  final bool found;

  const _Report({
    required this.title,
    required this.category,
    required this.posted,
    required this.place,
    required this.when,
    this.found = false,
  });
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  static const Color amber = Color(0xFFF59E0B);
  static const Color red = Color(0xFFE5484D);

  final _search = TextEditingController();
  final _categories = ['All', 'Pets', 'Keys', 'Phones', 'Bags'];
  String _filter = 'All';

  final _reports = const [
    _Report(
      title: 'Max — Golden Retriever',
      category: 'Pets',
      posted: 'Posted 2 hours ago',
      place: 'Ben Aknoun Park, Algiers',
      when: 'Today, 10:20 AM',
    ),
    _Report(
      title: 'Car keys — Toyota fob',
      category: 'Keys',
      posted: 'Posted 3 hours ago',
      place: 'Hydra, Algiers',
      when: 'Today, 9:15 AM',
    ),
    _Report(
      title: 'iPhone 13 — Midnight Blue',
      category: 'Phones',
      posted: 'Posted yesterday',
      place: 'Bab Ezzouar Tram Station',
      when: 'Yesterday, 18:30 PM',
    ),
    _Report(
      title: 'Black Leather Backpack',
      category: 'Bags',
      posted: 'Posted yesterday',
      place: 'University Campus',
      when: 'Yesterday, 16:45 PM',
      found: true,
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_Report> get _visible {
    final text = _search.text.trim().toLowerCase();
    return _reports.where((r) {
      final okCategory = _filter == 'All' || r.category == _filter;
      final okSearch = r.title.toLowerCase().contains(text);
      return okCategory && okSearch;
    }).toList();
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'Pets':
        return Icons.pets;
      case 'Keys':
        return Icons.key_outlined;
      case 'Phones':
        return Icons.smartphone_outlined;
      default:
        return Icons.shopping_bag_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reports = _visible;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.pushNamed(context, '/post-lost-item'),
        icon: const Icon(Icons.add),
        label: const Text(
          'Post lost item',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
          children: [
            // top bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.menu_open, color: AppColors.navy),
                Stack(
                  children: [
                    const Icon(Icons.notifications_none,
                        color: AppColors.navy, size: 26),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            // title
            Container(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.iconTile,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'COMMUNITY NETWORK',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Lost & found nearby',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Help neighbors reunite with the things they care about.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 16),

            // search
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search the community feed',
                hintStyle:
                    const TextStyle(color: AppColors.muted, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((c) {
                  final selected = c == _filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _filter = c),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.navy : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? AppColors.navy : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (c != 'All') ...[
                              Icon(_iconFor(c),
                                  size: 14,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.navy),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              c,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color:
                                    selected ? Colors.white : AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // count + sort
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${reports.length} active reports',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Row(
                  children: [
                    Text(
                      'Most recent',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down,
                        size: 16, color: AppColors.primary),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // cards
            if (reports.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: Text(
                    'No reports nearby yet',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
            else
              for (final r in reports) _buildCard(r),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(_Report r) {
    final color = r.found ? AppColors.green : AppColors.primary;
    final softBg = r.found ? AppColors.greenBg : AppColors.background;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // badge + category + menu
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: r.found ? AppColors.green : amber,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  r.found ? 'FOUND' : 'LOST',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(_iconFor(r.category), size: 13, color: AppColors.muted),
              const SizedBox(width: 4),
              Text(
                r.category.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const Icon(Icons.more_horiz, color: AppColors.muted),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            r.title,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            r.posted,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 12),

          // photo placeholder
          Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(_iconFor(r.category),
                      size: 38, color: color.withOpacity(0.35)),
                ),
                const Positioned(
                  right: 10,
                  bottom: 8,
                  child: Text(
                    'PHOTO',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // last seen box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: r.found
                        ? AppColors.greenBg
                        : const Color(0xFFFDE8E8),
                  ),
                  child: Icon(Icons.location_on,
                      size: 18, color: r.found ? AppColors.green : red),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.found ? 'FOUND AT' : 'LAST SEEN',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        r.place,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        r.when,
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // action button
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/chat'),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: r.found ? AppColors.greenBg : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    r.found ? Icons.mail_outline : Icons.visibility_outlined,
                    size: 17,
                    color: color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    r.found ? 'Contact Finder' : "I've seen it",
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 18, color: color),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}