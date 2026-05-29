import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    this.description,
    this.detailCategory,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.isFeatured = false,
    this.createdAt,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String? description;
  final String? detailCategory;
  final List<String> sizes;
  final bool isFeatured;
  final DateTime? createdAt;

  factory Product.fromFirestore(String id, Map<String, dynamic> data) {
    final created = data['createdAt'];
    DateTime? createdAt;
    if (created is Timestamp) {
      createdAt = created.toDate();
    }

    return Product(
      id: id,
      name: (data['name'] as String?)?.trim() ?? '',
      category: (data['category'] as String?)?.trim() ?? '',
      price: _numToDouble(data['price']),
      imageUrl: (data['imageUrl'] as String?)?.trim() ?? '',
      description: data['description'] as String?,
      detailCategory: data['detailCategory'] as String?,
      sizes: _parseSizesList(data['sizes']),
      isFeatured: data['isFeatured'] == true,
      createdAt: createdAt,
    );
  }

  factory Product.fromMap(String id, Map<String, dynamic> data) {
    return Product.fromFirestore(id, data);
  }
}

List<String> _parseSizesList(dynamic value) {
  if (value is! List) {
    return const ['S', 'M', 'L', 'XL'];
  }
  final out = value
      .map((e) => e.toString().trim())
      .where((s) => s.isNotEmpty)
      .toList();
  return out.isEmpty ? const ['S', 'M', 'L', 'XL'] : out;
}

double _numToDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return 0;
}
