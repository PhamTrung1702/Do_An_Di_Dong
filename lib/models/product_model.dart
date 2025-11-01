// lib/models/product_model.dart (Đã cập nhật)

import 'package:flutter/foundation.dart';
import './product_variant.dart';
import './review_model.dart'; // Thêm import này

class ProductModel with ChangeNotifier {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  bool isFavorite;
  final List<ProductVariant> variants;

  final double? originalPrice;
  final int soldCount;
  final List<String> galleryImages;
  final Map<String, String> specifications;
  final List<Review> reviews; // Thêm trường reviews

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isFavorite = false,
    this.variants = const [],
    this.originalPrice,
    this.soldCount = 0,
    this.galleryImages = const [],
    this.specifications = const {},
    this.reviews = const [], // Thêm vào constructor
  });

  // Tính toán điểm rating trung bình
  double get averageRating {
    if (reviews.isEmpty) {
      return 0.0;
    }
    return reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
  }

  factory ProductModel.fromMap(String id, Map<String, dynamic> map, [bool isFav = false]) {
    final variantsData = map['variants'] as Map<String, dynamic>?;
    final List<ProductVariant> loadedVariants = [];
    if (variantsData != null) {
      variantsData.forEach((variantId, variantMap) {
        loadedVariants.add(ProductVariant.fromMap(variantId, variantMap));
      });
    }

    final reviewsData = map['reviews'] as Map<String, dynamic>?;
    final List<Review> loadedReviews = [];
    if(reviewsData != null) {
      reviewsData.forEach((reviewId, reviewData) {
        loadedReviews.add(Review.fromMap(reviewId, reviewData));
      });
    }

    final galleryData = map['galleryImages'] as List<dynamic>?;
    final loadedGallery = galleryData?.map((url) => url.toString()).toList() ?? [];
    
    final specsData = map['specifications'] as Map<dynamic, dynamic>?;
    final loadedSpecs = specsData?.map((key, value) => MapEntry(key.toString(), value.toString())) ?? {};

    return ProductModel(
      id: id,
      title: map['title'] as String? ?? 'Sản phẩm mới',
      description: map['description'] as String? ?? 'Không có mô tả',
      price: (map['price'] as num? ?? 0).toDouble(),
      imageUrl: map['imageUrl'] as String? ?? '',
      isFavorite: isFav,
      variants: loadedVariants,
      originalPrice: (map['originalPrice'] as num?)?.toDouble(),
      soldCount: map['soldCount'] as int? ?? 0,
      galleryImages: loadedGallery,
      specifications: loadedSpecs,
      reviews: loadedReviews, // Gán dữ liệu reviews
    );
  }

  void toggleFavoriteStatus() {
    isFavorite = !isFavorite;
    notifyListeners();
  }

  ProductModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? imageUrl,
    bool? isFavorite,
    List<ProductVariant>? variants,
    double? originalPrice,
    int? soldCount,
    List<String>? galleryImages,
    Map<String, String>? specifications,
    List<Review>? reviews,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      variants: variants ?? this.variants,
      originalPrice: originalPrice ?? this.originalPrice,
      soldCount: soldCount ?? this.soldCount,
      galleryImages: galleryImages ?? this.galleryImages,
      specifications: specifications ?? this.specifications,
      reviews: reviews ?? this.reviews, // Thêm vào copyWith
    );
  }
}