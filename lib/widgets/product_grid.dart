import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../providers/products_provider.dart';
import 'product_item.dart';

class ProductGrid extends StatelessWidget {
  final bool showFavorites;

  const ProductGrid({super.key, required this.showFavorites});

  @override
  Widget build(BuildContext context) {
    final productsData = Provider.of<ProductsProvider>(context);
    final products = showFavorites ? productsData.favoriteItems : productsData.items;

    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Không tìm thấy sản phẩm nào.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return AnimationLimiter(
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        itemBuilder: (ctx, i) => AnimationConfiguration.staggeredGrid(
          position: i,
          duration: const Duration(milliseconds: 375),
          columnCount: 2, // Phải khớp với crossAxisCount bên dưới
          child: SlideAnimation(
            verticalOffset: 50.0,
            child: FadeInAnimation(
              child: ChangeNotifierProvider.value(
                value: products[i],
                child: const ProductItem(),
              ),
            ),
          ),
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2 / 3.2, // Tinh chỉnh tỉ lệ cho giao diện mới
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
      ),
    );
  }
}