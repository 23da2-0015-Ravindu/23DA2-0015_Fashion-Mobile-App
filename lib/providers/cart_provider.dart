import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order_model.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  CartProvider();

  final List<CartItem> _items = [];

  static const double deliveryFee = 500.0;

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  double get subtotal =>
      _items.fold<double>(0, (sum, line) => sum + line.lineTotal);

  double get totalWithDelivery =>
      isEmpty ? 0 : subtotal + deliveryFee;

  static bool _sameSizeLabel(String? a, String? b) {
    final na = (a ?? '').trim();
    final nb = (b ?? '').trim();
    return na == nb;
  }

  void addItem(
    Product product, {
    int quantity = 1,
    String? sizeLabel,
  }) {
    final i = _items.indexWhere(
      (c) =>
          c.product.id == product.id &&
          _sameSizeLabel(c.sizeLabel, sizeLabel),
    );
    if (i >= 0) {
      _items[i].quantity += quantity;
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity,
          sizeLabel: sizeLabel,
        ),
      );
    }
    notifyListeners();
  }

  void addItemsFromOrder(Order order) {
    for (final line in order.items) {
      if (line.quantity <= 0) continue;
      addItem(
        line.toCartProduct(),
        quantity: line.quantity,
        sizeLabel: line.sizeLabel,
      );
    }
  }

  void removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }

  void increaseQuantity(int index) {
    if (index < 0 || index >= _items.length) return;
    _items[index].quantity++;
    notifyListeners();
  }

  void decreaseQuantity(int index) {
    if (index < 0 || index >= _items.length) return;
    if (_items[index].quantity <= 1) return;
    _items[index].quantity--;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
