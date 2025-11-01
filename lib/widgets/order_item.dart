// lib/widgets/order_item.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/order_model.dart'; // <-- 1. SỬA: Dùng OrderModel
import '../models/cart_item_model.dart';
import '../providers/products_provider.dart';
import '../models/product_model.dart';
import '../utils/app_constants.dart';

class OrderItemWidget extends StatefulWidget {
  final OrderModel order; // <-- 2. SỬA: Dùng OrderModel

  const OrderItemWidget({super.key, required this.order}); // 3. SỬA: Dùng required

  @override
  State<OrderItemWidget> createState() => _OrderItemWidgetState();
}

class _OrderItemWidgetState extends State<OrderItemWidget> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.all(10),
      child: Column(
        children: [
          ListTile(
            title: Text(
              AppConstants.formatCurrency(widget.order.amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              DateFormat('dd/MM/yyyy HH:mm').format(widget.order.dateTime),
            ),
            trailing: IconButton(
              icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              onPressed: () {
                setState(() {
                  _expanded = !_expanded;
                });
              },
            ),
          ),
          // +++ 4. CẬP NHẬT GIAO DIỆN MỞ RỘNG (Giống yêu cầu của bạn) +++
          if (_expanded)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeIn,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
              height: min(widget.order.products.length * 75.0 + 10, 180), // Tăng chiều cao
              child: ListView(
                children: widget.order.products
                    .map(
                      (CartItemModel prod) {
                        // Lấy ảnh từ provider
                        ProductModel? product;
                        try {
                          product = productsProvider.findById(prod.productId);
                        } catch (e) {
                          product = null; 
                        }
                        final imageUrl = product?.imageUrl;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 25, // Tăng kích thước
                              backgroundColor: theme.colorScheme.surfaceVariant,
                              backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                                ? CachedNetworkImageProvider(imageUrl)
                                : null,
                              child: (imageUrl == null || imageUrl.isEmpty)
                                ? Text('${prod.quantity}x') // Hiển thị số lượng nếu không có ảnh
                                : null,
                            ),
                            title: Text(
                              prod.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: Text(
                              '${prod.quantity}x ${AppConstants.formatCurrency(prod.price)}',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      }
                    )
                    .toList(),
              ),
            )
          // --- HẾT PHẦN CẬP NHẬT ---
        ],
      ),
    );
  }
}