import 'package:flutter/material.dart';

class BrowseCategory {
  const BrowseCategory({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

const List<BrowseCategory> kHomeBrowseCategories = [
  BrowseCategory(label: 'Men', icon: Icons.male_outlined),
  BrowseCategory(label: 'Women', icon: Icons.female_outlined),
  BrowseCategory(label: 'Shoes', icon: Icons.hiking_outlined),
  BrowseCategory(label: 'Accessories', icon: Icons.watch_later_outlined),
];

const List<String> kProductCategoryFilterLabels = [
  'All',
  'Men',
  'Women',
  'Shoes',
  'Accessories',
];
