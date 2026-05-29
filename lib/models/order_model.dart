import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'product.dart';

class OrderLineItem {
  const OrderLineItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    this.sizeLabel,
  });

  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String? sizeLabel;

  factory OrderLineItem.fromMap(Map<String, dynamic> m) {
    final q = m['quantity'];
    int qty = 0;
    if (q is num) {
      qty = q.toInt();
    } else if (q != null) {
      qty = int.tryParse(q.toString()) ?? 0;
    }
    return OrderLineItem(
      productId: m['productId'] as String? ?? '',
      name: m['name'] as String? ?? '',
      imageUrl: m['imageUrl'] as String? ?? '',
      price: _numToDouble(m['price']),
      quantity: qty,
      sizeLabel: (m['sizeLabel'] as String?)?.trim().isEmpty == true
          ? null
          : m['sizeLabel'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': quantity,
        'sizeLabel': sizeLabel ?? '',
      };

  Product toCartProduct() {
    return Product(
      id: productId,
      name: name,
      category: 'Reorder',
      price: price,
      imageUrl: imageUrl,
    );
  }
}

class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.city,
    required this.note,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String userId;
  final List<OrderLineItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String fullName;
  final String phone;
  final String address;
  final String city;
  final String note;
  final OrderStatus status;
  final DateTime? createdAt;

  int get itemCount =>
      items.fold<int>(0, (acc, line) => acc + line.quantity);

  String get displayId =>
      id.length > 14 ? '#${id.substring(0, 12)}…' : '#$id';

  factory Order.fromFirestore(String id, Map<String, dynamic> data) {
    final itemsRaw = data['items'];
    final items = <OrderLineItem>[];
    if (itemsRaw is List) {
      for (final e in itemsRaw) {
        if (e is Map<String, dynamic>) {
          items.add(OrderLineItem.fromMap(e));
        } else if (e is Map) {
          items.add(OrderLineItem.fromMap(Map<String, dynamic>.from(e)));
        }
      }
    }

    final created = data['createdAt'];
    DateTime? createdAt;
    if (created is Timestamp) {
      createdAt = created.toDate();
    }

    return Order(
      id: id,
      userId: data['userId'] as String? ?? '',
      items: items,
      subtotal: _numToDouble(data['subtotal']),
      deliveryFee: _numToDouble(data['deliveryFee']),
      total: _numToDouble(data['total']),
      fullName: data['fullName'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String? ?? '',
      city: data['city'] as String? ?? '',
      note: data['note'] as String? ?? '',
      status: _parseOrderStatus(data['status'] as String?),
      createdAt: createdAt,
    );
  }

  factory Order.fromMap(String id, Map<String, dynamic> data) {
    return Order.fromFirestore(id, data);
  }
}

OrderStatus _parseOrderStatus(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'delivered':
      return OrderStatus.delivered;
    case 'cancelled':
      return OrderStatus.cancelled;
    case 'processing':
    default:
      return OrderStatus.processing;
  }
}

double _numToDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return 0;
}

enum OrderStatus {
  delivered,
  processing,
  cancelled;

  String get label {
    switch (this) {
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}
