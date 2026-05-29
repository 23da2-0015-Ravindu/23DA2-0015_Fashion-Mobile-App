import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../models/cart_item.dart';
import '../models/order_model.dart';

class OrderService {
  OrderService([FirebaseFirestore? firestore])
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String collectionName = 'orders';

  Future<String?> placeOrder({
    required String userId,
    required List<CartItem> cartItems,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String note,
  }) async {
    if (cartItems.isEmpty) {
      return 'Your cart is empty.';
    }
    try {
      final items = cartItems.map((c) {
        final p = c.product;
        return {
          'productId': p.id,
          'name': p.name,
          'imageUrl': p.imageUrl,
          'price': p.price,
          'quantity': c.quantity,
          'sizeLabel': c.sizeLabel ?? '',
        };
      }).toList();

      await _db.collection(collectionName).add({
        'userId': userId,
        'items': items,
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'city': city.trim(),
        'note': note.trim(),
        'status': 'Processing',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (_) {
      return 'Could not place order. Check your connection and try again.';
    }
  }

  Stream<List<Order>> streamOrdersForUser(String userId) {
    return _db
        .collection(collectionName)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => Order.fromFirestore(d.id, d.data()))
          .toList();
      list.sort((a, b) {
        final ca = a.createdAt;
        final cb = b.createdAt;
        if (ca != null && cb != null) {
          return cb.compareTo(ca);
        }
        if (ca == null && cb == null) {
          return 0;
        }
        if (ca == null) {
          return 1;
        }
        return -1;
      });
      return list;
    });
  }

  Future<String?> cancelOrder(String orderId) async {
    try {
      await _db.collection(collectionName).doc(orderId).update({
        'status': 'Cancelled',
      });
      return null;
    } catch (_) {
      return 'Could not cancel order. Try again.';
    }
  }
}
