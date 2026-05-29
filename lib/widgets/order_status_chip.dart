import 'package:flutter/material.dart';

import '../models/order_model.dart';

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    late Color border;

    switch (status) {
      case OrderStatus.delivered:
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        border = const Color(0xFFC8E6C9);
        break;
      case OrderStatus.processing:
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57C00);
        border = const Color(0xFFFFE082);
        break;
      case OrderStatus.cancelled:
        bg = const Color(0xFFF5F5F5);
        fg = const Color(0xFF757575);
        border = const Color(0xFFE0E0E0);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
