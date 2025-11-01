// lib/models/cart_item_model.dart (Cập nhật)

import 'package:flutter/foundation.dart';

class CartItemModel {
  final String id;
  final String productId;
  final String variantId; // 🎯 BỔ SUNG: ID của biến thể (ví dụ: Màu Xanh, Size L)
  final String title;
  final int quantity;
  final double price;
  final String imageUrl;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.variantId, // ✅ Yêu cầu bắt buộc
    required this.title,
    required this.quantity,
    required this.price,
     required this.imageUrl, 
  });
}