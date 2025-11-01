// lib/providers/cart_provider.dart (Đã cập nhật)

import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  Map<String, CartItemModel> _items = {};

  Map<String, CartItemModel> get items {
    return {..._items};
  }

  int get itemCount {
    // Sửa lại cách đếm để tính tổng số lượng sản phẩm, không phải số loại sản phẩm
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  // SỬA Ở ĐÂY: Hàm addItem được chuẩn hóa chỉ với các tham số được đặt tên
  void addItem({
    required String productId,
    required double price,
    required String title,
    required String variantId,
    required String imageUrl,
  }) {
    final itemKey = '${productId}_$variantId';

    if (_items.containsKey(itemKey)) {
      _items.update(
        itemKey,
        (existing) => CartItemModel(
          id: existing.id,
          productId: existing.productId,
          variantId: existing.variantId,
          title: existing.title,
          quantity: existing.quantity + 1,
          price: existing.price,
          imageUrl: existing.imageUrl,
        ),
      );
    } else {
      _items.putIfAbsent(
        itemKey,
        () => CartItemModel(
          id: DateTime.now().toString(),
          productId: productId,
          variantId: variantId,
          title: title,
          quantity: 1,
          price: price,
          imageUrl: imageUrl,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(String itemKey, int newQuantity) {
    if (!_items.containsKey(itemKey)) return;

    if (newQuantity <= 0) {
      _items.remove(itemKey);
    } else {
      _items.update(
        itemKey,
        (existing) => CartItemModel(
          id: existing.id,
          productId: existing.productId,
          variantId: existing.variantId,
          title: existing.title,
          quantity: newQuantity,
          price: existing.price,
          imageUrl: existing.imageUrl,
        ),
      );
    }
    notifyListeners();
  }

  void removeSingleItem(String itemKey) {
    if (!_items.containsKey(itemKey)) return;

    if (_items[itemKey]!.quantity > 1) {
      _items.update(
        itemKey,
        (existing) => CartItemModel(
          id: existing.id,
          productId: existing.productId,
          variantId: existing.variantId,
          title: existing.title,
          quantity: existing.quantity - 1,
          price: existing.price,
          imageUrl: existing.imageUrl,
        ),
      );
    } else {
      _items.remove(itemKey);
    }
    notifyListeners();
  }

  void removeItem(String itemKey) {
    _items.remove(itemKey);
    notifyListeners();
  }

  void clear() {
    _items = {};
    notifyListeners();
  }
}