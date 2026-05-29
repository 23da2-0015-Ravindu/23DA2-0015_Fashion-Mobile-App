import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../utils/app_colors.dart';

class WishlistHeartButton extends StatelessWidget {
  const WishlistHeartButton({
    super.key,
    required this.product,
  });

  final Product product;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user?.uid;
    final wishlist = context.watch<WishlistProvider>();
    final on = wishlist.isWishlisted(product.id);

    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () async {
          final err = await wishlist.toggle(product, uid);
          if (context.mounted && err != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(err)),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            on ? Icons.favorite : Icons.favorite_border,
            size: 20,
            color: on ? Colors.red.shade400 : AppColors.accent,
          ),
        ),
      ),
    );
  }
}
