import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/browse_categories.dart';
import '../navigation/auth_aware_navigation.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../utils/app_colors.dart';
import '../widgets/product_card.dart';

bool _productMatchesCategory(Product p, String selectedLabel) {
  if (selectedLabel == 'All') return true;
  return p.category.trim().toLowerCase() == selectedLabel.trim().toLowerCase();
}

bool _productMatchesSearch(Product p, String queryRaw) {
  final q = queryRaw.trim().toLowerCase();
  if (q.isEmpty) return true;
  if (p.name.toLowerCase().contains(q)) return true;
  if (p.category.toLowerCase().contains(q)) return true;
  final detail = p.detailCategory;
  if (detail != null && detail.toLowerCase().contains(q)) return true;
  return false;
}

String _emptyListMessage({
  required String searchText,
  required String category,
}) {
  if (searchText.trim().isNotEmpty) {
    return 'No products match your search.';
  }
  if (category != 'All') {
    return 'No products in this category.';
  }
  return 'No products yet.';
}

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _readInitialCategoryFromRoute = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readInitialCategoryFromRoute) return;
    _readInitialCategoryFromRoute = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && kProductCategoryFilterLabels.contains(args)) {
      _selectedCategory = args;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String label) {
    setState(() => _selectedCategory = label);
  }

  void _onSearchChanged(String _) {
    setState(() {});
  }

  void _openProductDetail(Product product) {
    Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: product,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<List<Product>>(
      stream: _productService.streamAllProducts(),
      builder: (context, snapshot) {
        final all = snapshot.data ?? [];
        final searchText = _searchController.text;
        final products = all
            .where((p) => _productMatchesCategory(p, _selectedCategory))
            .where((p) => _productMatchesSearch(p, searchText))
            .toList();
        final count = products.length;
        final waiting =
            snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: AppBar(
            backgroundColor: AppColors.pageBackground,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            scrolledUnderElevation: 0.5,
            centerTitle: false,
            leading: showAuthAwareBackButton(context)
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            automaticallyImplyLeading: false,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Products',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  waiting
                      ? '…'
                      : '$count ${count == 1 ? 'item' : 'items'}',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                color: AppColors.textPrimary,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.cart);
                },
                tooltip: 'Cart',
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              color: Colors.grey.shade500,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: _onSearchChanged,
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  hintText: 'Search products...',
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  hintStyle: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kProductCategoryFilterLabels.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final label = kProductCategoryFilterLabels[index];
                            final selected = _selectedCategory == label;
                            return FilterChip(
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) => _onCategorySelected(label),
                              showCheckmark: false,
                              selectedColor: AppColors.accent.withValues(alpha: 0.18),
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.accent
                                    : Colors.grey.shade300,
                              ),
                              labelStyle: textTheme.labelLarge?.copyWith(
                                color: selected ? AppColors.accent : AppColors.textPrimary,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: waiting
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : snapshot.hasError
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  'Could not load products.',
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : products.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      _emptyListMessage(
                                        searchText: _searchController.text,
                                        category: _selectedCategory,
                                      ),
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                )
                              : GridView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 0, 20, 28),
                                  itemCount: products.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 14,
                                    crossAxisSpacing: 14,
                                    childAspectRatio: 0.68,
                                  ),
                                  itemBuilder: (context, index) {
                                    final p = products[index];
                                    return ProductCard(
                                      product: p,
                                      onTap: () => _openProductDetail(p),
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
