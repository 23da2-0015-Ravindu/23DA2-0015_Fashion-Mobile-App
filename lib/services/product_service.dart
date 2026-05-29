import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';

class ProductService {
  ProductService([FirebaseFirestore? firestore])
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String collectionName = 'products';

  Stream<List<Product>> streamFeaturedProducts() {
    return _db
        .collection(collectionName)
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map(_docsToSortedProducts);
  }

  Stream<List<Product>> streamAllProducts() {
    return _db.collection(collectionName).snapshots().map(_docsToSortedProducts);
  }

  Stream<List<Product>> streamProductsByCategory(String category) {
    return _db
        .collection(collectionName)
        .where('category', isEqualTo: category)
        .snapshots()
        .map(_docsToSortedProducts);
  }

  List<Product> _docsToSortedProducts(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs
        .map((d) => Product.fromFirestore(d.id, d.data()))
        .toList();
    list.sort(_compareByCreatedThenName);
    return list;
  }

  static int _compareByCreatedThenName(Product a, Product b) {
    final ca = a.createdAt;
    final cb = b.createdAt;
    if (ca != null && cb != null && ca != cb) {
      return cb.compareTo(ca);
    }
    if (ca != null && cb == null) return -1;
    if (ca == null && cb != null) return 1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}
