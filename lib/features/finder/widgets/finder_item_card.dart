import 'package:flutter/material.dart';

import '../services/finder_service.dart';
import '../../../core/widgets/storage_image.dart';
import 'finder_privacy_badge.dart';

class FinderItemCard extends StatelessWidget {
  final PublicFoundItem item;

  const FinderItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B2A49), Color(0xFF2F6BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FinderPrivacyBadge(),
          const SizedBox(height: 22),

          Row(
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: item.imagePath.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: StorageImage(
                          path: item.imagePath,
                          fit: BoxFit.cover,
                          fallback: Icon(
                            item.category.toLowerCase() == 'pet'
                                ? Icons.pets
                                : Icons.inventory_2_outlined,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : Icon(
                        item.category.toLowerCase() == 'pet'
                            ? Icons.pets
                            : Icons.inventory_2_outlined,
                        size: 36,
                        color: Colors.white,
                      ),
              ),
              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOU FOUND',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.name}!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            item.description,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
