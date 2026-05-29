import 'product.dart';

class CartItem {
  CartItem({
    required this.product,
    this.quantity = 1,
    this.sizeLabel,
  });

  final Product product;
  int quantity;

  final String? sizeLabel;

  String get categorySizeLine {
    final s = sizeLabel;
    if (s == null || s.isEmpty) return product.category;
    return '${product.category} · Size $s';
  }

  double get lineTotal => product.price * quantity;
}
