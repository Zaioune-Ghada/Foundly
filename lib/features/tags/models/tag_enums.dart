import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Categories agreed for Sprint 1. Stored as the stable [key] string.
enum TagCategory {
  pets('pets', 'cat_pets', Icons.pets),
  keys('keys', 'cat_keys', Icons.key),
  phones('phones', 'cat_phones', Icons.smartphone),
  bags('bags', 'cat_bags', Icons.backpack_outlined),
  wallets('wallets', 'cat_wallets', Icons.account_balance_wallet_outlined),
  luggage('luggage', 'cat_luggage', Icons.luggage_outlined);

  const TagCategory(this.key, this.labelKey, this.icon);

  final String key;
  final String labelKey;
  final IconData icon;

  static TagCategory fromKey(String? value) {
    return values.firstWhere(
      (category) => category.key == value,
      orElse: () => TagCategory.pets,
    );
  }
}

/// `protected / lost / recovered / disabled`.
///
/// `FOUND` shown on the design's tag card is derived from an open found report,
/// it is not a stored status — that keeps a single source of truth.
enum TagStatus {
  protected('protected', 'status_protected', FoundlyColors.success),
  lost('lost', 'status_lost', FoundlyColors.warning),
  recovered('recovered', 'status_recovered', FoundlyColors.electric),
  disabled('disabled', 'status_disabled', FoundlyColors.mutedText);

  const TagStatus(this.key, this.labelKey, this.color);

  final String key;
  final String labelKey;
  final Color color;

  static TagStatus fromKey(String? value) {
    return values.firstWhere(
      (status) => status.key == value,
      orElse: () => TagStatus.protected,
    );
  }
}
