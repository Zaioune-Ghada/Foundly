```dart
import 'package:flutter/material.dart';

class StoreHeader extends StatelessWidget {
  final VoidCallback onCartTap;
  final VoidCallback? onNotificationTap;

  const StoreHeader({
    super.key,
    required this.onCartTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF071F78);
    const blue = Color(0xFF0D55F5);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text(
              'foundly',
              style: TextStyle(
                color: navy,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onNotificationTap,
              child: const Icon(
                Icons.notifications_active,
                color: blue,
                size: 27,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: onCartTap,
          icon: const Icon(
            Icons.shopping_bag_outlined,
            color: navy,
            size: 27,
          ),
        ),
      ],
    );
  }
}
```