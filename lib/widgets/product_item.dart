// lib/widgets/product_item.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../screens/product_detail_screen.dart';

class ProductItem extends StatelessWidget {
  const ProductItem({super.key});

  @override
  Widget build(BuildContext context) {
    final product = Provider.of<ProductModel>(context, listen: false);
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final currencyFormatter = NumberFormat("#,##0", "vi_VN");

    final double discountPercent = (product.originalPrice != null &&
            product.originalPrice! > product.price)
        ? ((product.originalPrice! - product.price) / product.originalPrice! * 100)
        : 0;
    final bool isOutOfStock =
        product.variants.isNotEmpty && product.variants.every((v) => v.stock == 0);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          ProductDetailScreen.routeName,
          arguments: product.id,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Ảnh sản phẩm ---
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: product.id,
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: Colors.grey[200]),
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Consumer<ProductModel>(
                        builder: (ctx, prod, _) => GestureDetector(
                          // +++ SỬA LỖI Ở ĐÂY +++
                          onTap: () {
                            // Chỉ cần gọi provider. 
                            // Provider sẽ tự động thay đổi trạng thái và cập nhật icon.
                            productsProvider.toggleFavorite(prod.id);
                          },
                          // --- HẾT PHẦN SỬA ---
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              prod.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: prod.isFavorite
                                  ? Colors.redAccent
                                  : Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isOutOfStock)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.5),
                          child: const Center(
                            child: Text(
                              'HẾT HÀNG',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // --- Nội dung thông tin ---
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${currencyFormatter.format(product.price)}₫',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    if (discountPercent > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            '${currencyFormatter.format(product.originalPrice)}₫',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE8E8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '-${discountPercent.round()}%',
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),

                    // --- Nút thêm vào giỏ hàng ---
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                        label: const Text('Thêm giỏ hàng', style: TextStyle(fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: isOutOfStock
                            ? null
                            : () {
                                final bool hasVariants = product.variants.isNotEmpty;
                                final bool hasMultipleVariants = product.variants.length > 1;

                                if (hasMultipleVariants) {
                                  // 1. Có nhiều biến thể -> Đẩy qua màn hình chi tiết
                                  Navigator.of(context).pushNamed(
                                    ProductDetailScreen.routeName,
                                    arguments: product.id,
                                  );
                                } else {
                                  // 2. Chỉ có 1 hoặc 0 biến thể -> Thêm trực tiếp
                                  final String variantIdToAdd = hasVariants 
                                      ? product.variants.first.id 
                                      : 'default';
                                  
                                  final String itemKey = '${product.id}_$variantIdToAdd';

                                  cart.addItem(
                                    productId: product.id,
                                    variantId: variantIdToAdd,
                                    price: product.price,
                                    title: product.title,
                                    imageUrl: product.imageUrl,
                                  );

                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Đã thêm vào giỏ hàng!'),
                                      duration: const Duration(seconds: 2),
                                      action: SnackBarAction(
                                        label: 'Hoàn tác',
                                        onPressed: () {
                                          cart.removeSingleItem(itemKey);
                                        },
                                      ),
                                    ),
                                  );
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}