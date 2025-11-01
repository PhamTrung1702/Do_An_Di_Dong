// lib/screens/product_detail_screen.dart (Đã cập nhật)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product_model.dart';
import '../models/product_variant.dart';
import '../models/review_model.dart';
import './checkout_screen.dart';
import './add_review_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  static const routeName = '/product-detail';
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedImageUrl;
  ProductVariant? _selectedVariant;
  var _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final productId = ModalRoute.of(context)!.settings.arguments as String;
      final product = Provider.of<ProductsProvider>(context, listen: false).findById(productId);
      
      _selectedImageUrl = product.imageUrl;

      if (product.variants.isNotEmpty) {
        _selectedVariant = product.variants.firstWhere(
          (v) => v.stock > 0,
          orElse: () => product.variants.first,
        );
      }
      _isInit = false;
    }
  }

  // SỬA LỖI Ở ĐÂY: Cập nhật widget `_buildActionButtons`
  Widget _buildActionButtons(BuildContext context, CartProvider cart, ProductModel product) {
    final hasVariants = product.variants.isNotEmpty;
    final bool canAction = (hasVariants && _selectedVariant != null && _selectedVariant!.stock > 0) || !hasVariants;
    final String variantId = hasVariants ? (_selectedVariant?.id ?? '') : 'default';
    final String itemKey = '${product.id}_$variantId';

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add_shopping_cart_outlined),
            label: const Text('THÊM VÀO GIỎ'),
            onPressed: !canAction ? null : () {
              cart.addItem(
                productId: product.id,
                price: product.price,
                title: product.title,
                variantId: variantId,
                imageUrl: product.imageUrl,
              );
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('🛒 Đã thêm sản phẩm vào giỏ hàng!'),
                  action: SnackBarAction(label: 'HOÀN TÁC', onPressed: () => cart.removeSingleItem(itemKey)),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: !canAction ? null : () {
              cart.addItem(
                productId: product.id,
                price: product.price,
                title: product.title,
                variantId: variantId,
                imageUrl: product.imageUrl,
              );
              Navigator.of(context).pushNamed(CheckoutScreen.routeName);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(canAction ? 'MUA NGAY' : 'HẾT HÀNG'),
          ),
        ),
      ],
    );
  }
  
  
  
  @override
  Widget build(BuildContext context) {
    final productId = ModalRoute.of(context)!.settings.arguments as String;
    
    return Consumer<ProductsProvider>(
      builder: (ctx, productsData, _) {
        final loadedProduct = productsData.findById(productId);
        final cart = Provider.of<CartProvider>(context, listen: false);

        return Scaffold(
          appBar: AppBar(
            title: Text(loadedProduct.title),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageGallery(loadedProduct),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: _buildPriceSection(loadedProduct),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                  child: _buildRatingSection(loadedProduct),
                ),
                if (loadedProduct.variants.isNotEmpty)
                  _buildVariantSelector(loadedProduct.variants),
                const SizedBox(height: 16),
                _buildInfoTabs(loadedProduct),
                _buildReviewsSection(context, loadedProduct),
                const SizedBox(height: 120),
              ],
            ),
          ),
          bottomSheet: Container(
             padding: EdgeInsets.only(
                left: 16, 
                right: 16, 
                top: 10, 
                bottom: MediaQuery.of(context).padding.bottom + 10
              ),
             width: double.infinity,
             decoration: BoxDecoration(
               color: Theme.of(context).cardColor,
               boxShadow: [
                 BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0,-2)),
               ]
             ),
             child: _buildActionButtons(context, cart, loadedProduct),
          ),
        );
      },
    );
  }

  Widget _buildRatingSection(ProductModel product) {
    return Row(
      children: [
        ...List.generate(5, (index) => Icon(index < product.averageRating ? Icons.star : Icons.star_border, color: Colors.amber, size: 20)),
        const SizedBox(width: 8),
        Text('${product.averageRating.toStringAsFixed(1)} (${product.reviews.length} đánh giá)', style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
  
  Widget _buildReviewsSection(BuildContext context, ProductModel product) {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Đánh giá sản phẩm (${product.reviews.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton.icon(
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Viết đánh giá'),
                onPressed: () => Navigator.of(context).pushNamed(AddReviewScreen.routeName, arguments: product.id),
              ),
            ],
          ),
          const Divider(),
          if (product.reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Center(child: Text('Chưa có đánh giá nào cho sản phẩm này.')),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: product.reviews.length,
              itemBuilder: (ctx, index) {
                final review = product.reviews.reversed.toList()[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(review.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Text(DateFormat('dd/MM/yyyy').format(review.dateTime), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 4),
                       Row(children: List.generate(5, (i) => Icon(i < review.rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 16))),
                      const SizedBox(height: 6),
                      Text(review.comment),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
  
  Widget _buildVariantSelector(List<ProductVariant> variants) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lựa chọn:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: variants.map((variant) {
              final isSelected = _selectedVariant?.id == variant.id;
              final isOutOfStock = variant.stock == 0;
              return ChoiceChip(
                label: Text(variant.name),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : (isOutOfStock ? Colors.grey : Colors.black),
                  decoration: isOutOfStock ? TextDecoration.lineThrough : null,
                ),
                selected: isSelected,
                selectedColor: Theme.of(context).primaryColor,
                backgroundColor: isOutOfStock ? Colors.grey[200] : Theme.of(context).cardColor,
                onSelected: isOutOfStock ? null : (selected) {
                  if (selected) setState(() => _selectedVariant = variant);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery(ProductModel product) {
    final displayImages = product.galleryImages.isNotEmpty ? product.galleryImages : [product.imageUrl];
    return Column(
      children: [
        Hero(
          tag: product.id,
          child: Container(
            height: 300,
            width: double.infinity,
            color: Theme.of(context).cardColor,
            child: CachedNetworkImage(
              imageUrl: _selectedImageUrl ?? product.imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) => Container(color: Colors.grey[200]),
              errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image, size: 60, color: Colors.grey)),
            ),
          ),
        ),
        if (displayImages.length > 1)
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            color: Theme.of(context).cardColor,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: displayImages.length,
              itemBuilder: (ctx, i) {
                final imageUrl = displayImages[i];
                return GestureDetector(
                  onTap: () => setState(() => _selectedImageUrl = imageUrl),
                  child: Container(
                    width: 64,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _selectedImageUrl == imageUrl ? Theme.of(context).primaryColor : Colors.grey.shade300,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: Colors.grey[200]),
                        errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPriceSection(ProductModel product) {
    final currencyFormatter = NumberFormat("#,##0", "vi_VN");
    return Row(
      children: [
        Text('${currencyFormatter.format(product.price)}₫', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary)),
        if (product.originalPrice != null && product.originalPrice! > product.price)
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text('${currencyFormatter.format(product.originalPrice)}₫', style: const TextStyle(fontSize: 16, color: Colors.grey, decoration: TextDecoration.lineThrough)),
          ),
      ],
    );
  }
  
  Widget _buildInfoTabs(ProductModel product) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Mô tả & Thông số'), Tab(text: 'Hướng dẫn')]),
          SizedBox(
            height: 200 + (product.specifications.length * 48.0),
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.description, textAlign: TextAlign.justify),
                      const SizedBox(height: 20),
                      if(product.specifications.isNotEmpty) _buildSpecifications(product.specifications),
                    ],
                  ),
                ),
                const Center(child: Text('Nội dung hướng dẫn...')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecifications(Map<String, String> specs) {
    var specItems = specs.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Thông số sản phẩm", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: specItems.length,
          itemBuilder: (context, index) {
            final item = specItems[index];
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              color: index % 2 == 0 ? Colors.grey.withOpacity(0.1) : Colors.transparent,
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text(item.key, style: const TextStyle(fontWeight: FontWeight.w500))),
                  Expanded(flex: 3, child: Text(item.value)),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}