import 'package:flutter/foundation.dart';

class ProductVariant {
  final String id;
  final String name;
  final int stock;

  ProductVariant({
    required this.id,
    required this.name,
    required this.stock,
  });

  // 🎯 Hàm tiện ích để tạo Map cho Firebase
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'stock': stock,
    };
  }
  
  // 🎯 Hàm tạo từ Map của Firebase
  factory ProductVariant.fromMap(String id, Map<String, dynamic> data) {
    // Đảm bảo kiểu dữ liệu an toàn khi đọc từ Firebase (có thể là num)
    return ProductVariant(
      id: id,
      name: data['name'] as String,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
    );
  }
  
  // 🎯 Hàm tiện ích copyWith
  ProductVariant copyWith({
    String? id,
    String? name,
    int? stock,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      name: name ?? this.name,
      stock: stock ?? this.stock,
    );
  }
}
