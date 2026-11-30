import 'package:flutter/material.dart';

/// Community categories. Stored as the stable [key] string.
enum PostCategory {
  pets('pets', 'cat_pets', Icons.pets),
  keys('keys', 'cat_keys', Icons.key),
  phones('phones', 'cat_phones', Icons.smartphone),
  bags('bags', 'cat_bags', Icons.backpack_outlined),
  wallets('wallets', 'cat_wallets', Icons.account_balance_wallet_outlined),
  luggage('luggage', 'cat_luggage', Icons.luggage_outlined);

  const PostCategory(this.key, this.labelKey, this.icon);

  final String key;
  final String labelKey;
  final IconData icon;

  static PostCategory fromKey(String? value) {
    return values.firstWhere(
      (category) => category.key == value,
      orElse: () => PostCategory.pets,
    );
  }
}

enum PostStatus {
  active('active'),
  recovered('recovered');

  const PostStatus(this.key);
  final String key;

  static PostStatus fromKey(String? value) {
    return values.firstWhere(
      (status) => status.key == value,
      orElse: () => PostStatus.active,
    );
  }
}
