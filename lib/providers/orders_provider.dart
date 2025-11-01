// lib/providers/orders_provider.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/order_model.dart';
import '../models/cart_item_model.dart';

const String _baseUrl = 'https://doandidong-63866-default-rtdb.firebaseio.com';

class OrdersProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  final String? userId;

  OrdersProvider(this.userId, List<OrderModel> orders) {
    _orders = orders;
  }

  List<OrderModel> get orders => [..._orders];

  Future<String?> _getAuthToken() async {
    return await FirebaseAuth.instance.currentUser?.getIdToken();
  }

  Future<void> fetchOrders() async {
    // ... (Giữ nguyên) ...
    final token = await _getAuthToken();
    if (token == null || userId == null) {
      _orders = [];
      notifyListeners();
      return;
    }

    final url = '$_baseUrl/orders/$userId.json?auth=$token';

    try {
      final response = await http.get(Uri.parse(url));
      final extractedData = json.decode(response.body) as Map<String, dynamic>?;

      if (extractedData == null) {
        _orders = [];
        notifyListeners();
        return;
      }

      final List<OrderModel> loadedOrders = [];
      extractedData.forEach((orderId, orderData) {
        loadedOrders.add(
          OrderModel(
            id: orderId,
            amount: (orderData['amount'] as num).toDouble(),
            products: (orderData['products'] as List<dynamic>)
                .map(
                  (item) => CartItemModel(
                    id: item['id'],
                    productId: item['productId'],
                    variantId: item['variantId'] ?? 'default',
                    title: item['title'],
                    quantity: item['quantity'] as int,
                    price: (item['price'] as num).toDouble(),
                    imageUrl: item['imageUrl'] ?? '',
                  ),
                )
                .toList(),
            dateTime: DateTime.parse(orderData['dateTime']),
            userId: userId!,
            status: orderData['status'] as String? ?? 'Đang chờ xử lý',
            shippingAddress: orderData['shippingAddress'] as String? ?? 'Không rõ',
            paymentMethod: orderData['paymentMethod'] as String? ?? 'COD',
          ),
        );
      });

      _orders = loadedOrders.reversed.toList();
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // +++ SỬA HÀM NÀY: Thêm tham số paymentCardId (tùy chọn) +++
  Future<String> addOrder(List<CartItemModel> cartProducts, double finalTotal,
      String shippingAddress, String paymentMethod, [String? paymentCardId]) async {
    final token = await _getAuthToken();
    if (token == null || userId == null) {
      throw Exception('Vui lòng đăng nhập để đặt hàng.');
    }

    final url = '$_baseUrl/orders/$userId.json?auth=$token';
    final timestamp = DateTime.now();

    try {
      final orderData = {
        'amount': finalTotal,
        'dateTime': timestamp.toIso8601String(),
        'products': cartProducts
            .map((cp) => {
                  'id': cp.id,
                  'productId': cp.productId,
                  'variantId': cp.variantId,
                  'title': cp.title,
                  'quantity': cp.quantity,
                  'price': cp.price,
                  'imageUrl': cp.imageUrl,
                })
            .toList(),
        'status': 'Đang chờ xử lý',
        'shippingAddress': shippingAddress,
        'paymentMethod': paymentMethod,
        'paymentCardId': paymentCardId, // <-- Thêm ID thẻ vào DB
      };

      final response = await http.post(
        Uri.parse(url),
        body: json.encode(orderData),
      );

      if (response.statusCode >= 400) {
        throw Exception('Lỗi đặt hàng: ${response.statusCode} - ${response.body}');
      }

      final newId = json.decode(response.body)['name'] as String;

      await _decreaseStock(cartProducts, token);

      _orders.insert(
        0,
        OrderModel(
          id: newId,
          amount: finalTotal,
          products: cartProducts,
          dateTime: timestamp,
          userId: userId!,
          status: 'Đang chờ xử lý',
          shippingAddress: shippingAddress,
          paymentMethod: paymentMethod,
          // (Lưu ý: OrderModel của bạn chưa có trường paymentCardId,
          // nên nó sẽ không được lưu trong state _orders,
          // nhưng nó đã được lưu lên Firebase)
        ),
      );
      notifyListeners();

      return newId;
    } catch (error) {
      rethrow;
    }
  }
  // --- HẾT PHẦN SỬA ---

  Future<void> _decreaseStock(List<CartItemModel> cartItems, String token) async {
    // ... (Giữ nguyên) ...
     Map<String, Map<String, int>> stockUpdates = {};

    for (var item in cartItems) {
      if (!stockUpdates.containsKey(item.productId)) {
        stockUpdates[item.productId] = {};
      }
      stockUpdates[item.productId]![item.variantId] = -item.quantity;
    }

    for (var productId in stockUpdates.keys) {
      final productUrl = '$_baseUrl/products/$productId/variants.json?auth=$token';

      try {
        final response = await http.get(Uri.parse(productUrl));
        final variantsData = json.decode(response.body) as Map<String, dynamic>?;

        if (variantsData == null) continue;

        Map<String, dynamic> patchData = {};

        stockUpdates[productId]!.forEach((variantId, decreaseAmount) {
          final currentStock = variantsData[variantId]?['stock'] as int? ?? 0;
          final newStock = currentStock + decreaseAmount;

          patchData['$variantId/stock'] = newStock >= 0 ? newStock : 0;
        });

        if (patchData.isNotEmpty) {
          final patchUrl = '$_baseUrl/products/$productId/variants.json?auth=$token';
          await http.patch(
            Uri.parse(patchUrl),
            body: json.encode(patchData),
          );
        }
      } catch (error) {
        debugPrint('Lỗi khi giảm stock cho $productId: $error');
      }
    }
  }

  Future<List<OrderModel>> fetchAllOrders() async {
    // ... (Giữ nguyên) ...
     final token = await _getAuthToken();
    if (token == null) return [];

    final url = '$_baseUrl/orders.json?auth=$token';

    try {
      final response = await http.get(Uri.parse(url));
      final extractedData = json.decode(response.body) as Map<String, dynamic>?;

      if (extractedData == null) return [];

      final List<OrderModel> loadedOrders = [];

      extractedData.forEach((uId, userOrders) {
        (userOrders as Map<String, dynamic>).forEach((orderId, orderData) {
          final List<CartItemModel> products =
              (orderData['products'] as List<dynamic>)
                  .map(
                    (item) => CartItemModel(
                      id: item['id'],
                      productId: item['productId'],
                      variantId: item['variantId'] ?? 'default',
                      title: item['title'],
                      quantity: item['quantity'] as int,
                      price: (item['price'] as num).toDouble(),
                      imageUrl: item['imageUrl'] ?? '',
                    ),
                  )
                  .toList();

          loadedOrders.add(OrderModel(
            id: orderId,
            amount: (orderData['amount'] as num).toDouble(),
            dateTime: DateTime.parse(orderData['dateTime']),
            products: products,
            userId: uId,
            status: orderData['status'] as String? ?? 'Đang chờ xử lý',
            shippingAddress: orderData['shippingAddress'] as String? ?? 'Không rõ',
            paymentMethod: orderData['paymentMethod'] as String? ?? 'COD',
          ));
        });
      });

      return loadedOrders.reversed.toList();
    } catch (error) {
      debugPrint('Lỗi khi fetchAllOrders: $error');
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String uId, String newStatus) async {
    // ... (Giữ nguyên) ...
     final token = await _getAuthToken();
    if (token == null) {
      throw Exception('Lỗi xác thực: Không có Token Admin.');
    }

    final url = '$_baseUrl/orders/$uId/$orderId.json?auth=$token';

    try {
      final response = await http.patch(
        Uri.parse(url),
        body: json.encode({'status': newStatus}),
      );

      if (response.statusCode >= 400) {
        throw Exception('Lỗi cập nhật trạng thái đơn hàng: ${response.body}');
      }

      if (uId == userId) {
        final orderIndex = _orders.indexWhere((order) => order.id == orderId);
        if (orderIndex != -1) {
          _orders[orderIndex] = _orders[orderIndex].copyWith(status: newStatus);
          notifyListeners();
        }
      }
    } catch (error) {
      rethrow;
    }
  }
}