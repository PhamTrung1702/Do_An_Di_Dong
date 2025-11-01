// lib/models/order_model.dart

import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';

class OrderModel {
  final String id;
  final double amount;
  final List<CartItemModel> products;
  final DateTime dateTime;
  final String userId;
  final String status;
  final String shippingAddress;
  final String paymentMethod; // ✅ BỔ SUNG: Phương thức Thanh toán

  OrderModel({
    required this.id,
    required this.amount,
    required this.products,
    required this.dateTime,
    required this.userId, 
    this.status = 'Pending',
    this.shippingAddress = 'Chưa cung cấp',
    this.paymentMethod = 'COD', // ✅ Giá trị mặc định là COD
  });
  
  // Cập nhật copyWith để bao gồm paymentMethod
  OrderModel copyWith({
    String? id,
    double? amount,
    List<CartItemModel>? products,
    DateTime? dateTime,
    String? userId,
    String? status,
    String? shippingAddress, 
    String? paymentMethod, // ✅ Thêm paymentMethod
  }) {
    return OrderModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      products: products ?? this.products,
      dateTime: dateTime ?? this.dateTime,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod, // ✅ Cập nhật giá trị
    );
  }
}