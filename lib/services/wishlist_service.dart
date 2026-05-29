import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';

class WishlistService {
  WishlistService([FirebaseFirestore? firestore])
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _wishlistCol(String uid) {
    return _db.collection('users').doc(uid).collection('wishlist');
  }

  Stream<Set<String>> streamWishlistIds(String uid) {
    return _wishlistCol(uid).snapshots().map(
          (snap) => snap.docs.map((d) => d.id).toSet(),
        );
  }

  Stream<List<WishlistItem>> streamWishlist(String uid) {
    return _wishlistCol(uid).snapshots().map((snap) {
      final list = snap.docs.map(WishlistItem.fromDoc).toList();
      list.sort((a, b) {
        final ta = a.addedAt;
        final tb = b.addedAt;
        if (ta == null && tb == null) return 0;
        if (ta == null) return 1;
        if (tb == null) return -1;
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  Stream<bool> isWishlistedStream(String uid, String productId) {
    return _wishlistCol(uid).doc(productId).snapshots().map((d) => d.exists);
  }

  Future<void> addToWishlist(String uid, Product product) async {
    await _wishlistCol(uid).doc(product.id).set({
      'productId': product.id,
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromWishlist(String uid, String productId) async {
    await _wishlistCol(uid).doc(productId).delete();
  }

  Future<void> toggleWishlist(String uid, Product product) async {
    final doc = _wishlistCol(uid).doc(product.id);
    final snap = await doc.get();
    if (snap.exists) {
      await doc.delete();
    } else {
      await addToWishlist(uid, product);
    }
  }
}

class WishlistItem {
  const WishlistItem({
    required this.productId,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    this.addedAt,
  });

  final String productId;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final DateTime? addedAt;

  factory WishlistItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data();
    if (m == null) {
      return WishlistItem(
        productId: doc.id,
        name: '',
        category: '',
        price: 0,
        imageUrl: '',
        addedAt: null,
      );
    }
    final ts = m['addedAt'];
    DateTime? addedAt;
    if (ts is Timestamp) {
      addedAt = ts.toDate();
    }
    return WishlistItem(
      productId: m['productId'] as String? ?? doc.id,
      name: m['name'] as String? ?? '',
      category: m['category'] as String? ?? '',
      price: _numToDouble(m['price']),
      imageUrl: m['imageUrl'] as String? ?? '',
      addedAt: addedAt,
    );
  }

  Product toProduct() {
    return Product(
      id: productId,
      name: name,
      category: category,
      price: price,
      imageUrl: imageUrl,
    );
  }
}

double _numToDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return 0;
}
