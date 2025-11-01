// lib/widgets/cart_item_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/app_constants.dart';
import 'package:cached_network_image/cached_network_image.dart'; // <-- 1. THÊM IMPORT

class CartItemWidget extends StatefulWidget {
  final String id;
  final String itemKey;
  final String productId;
  final String title;
  final int quantity;
  final double price;
  final String imageUrl; // <-- 2. THÊM imageUrl VÀO

  const CartItemWidget({
    super.key,
    required this.id,
    required this.itemKey,
    required this.productId,
    required this.title,
    required this.quantity,
    required this.price,
    required this.imageUrl, // <-- 3. THÊM imageUrl VÀO
  });

  @override
  State<CartItemWidget> createState() => _CartItemWidgetState();
}

class _CartItemWidgetState extends State<CartItemWidget> {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Dismissible(
      key: ValueKey(widget.id),
      background: Container(
        color: Theme.of(context).colorScheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
        child: const Icon(Icons.delete, color: Colors.white, size: 40),
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) {
        return showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Bạn chắc chắn?'),
            content: const Text('Bạn muốn xóa sản phẩm này khỏi giỏ hàng?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Không'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Có'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        cart.removeItem(widget.itemKey);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ListTile(
            // +++ 4. SỬA WIDGET 'LEADING' ĐỂ HIỂN THỊ ẢNH +++
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey.shade300, // Màu nền mờ khi tải ảnh
              // Dùng CachedNetworkImageProvider để tải và cache ảnh
              backgroundImage: CachedNetworkImageProvider(widget.imageUrl),
              onBackgroundImageError: (exception, stackTrace) {
                // Xử lý nếu ảnh bị lỗi (tùy chọn)
                print('Lỗi tải ảnh giỏ hàng: $exception');
              },
            ),
            // --- HẾT PHẦN SỬA ---
            title: Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Tổng: ${AppConstants.formatCurrency(widget.price * widget.quantity)}',
              // Bạn cũng có thể hiển thị giá đơn vị ở đây nếu muốn
              // subtitle: Text(
              //  'Giá: ${AppConstants.formatCurrency(widget.price)}\n'
              //  'Tổng: ${AppConstants.formatCurrency(widget.price * widget.quantity)}',
              // ),
              // isThreeLine: true, // Thêm dòng này nếu bạn dùng 2 dòng subtitle
            ),
            trailing: SizedBox(
              width: 120,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    color: Theme.of(context).colorScheme.primary,
                    onPressed: () {
                      if (widget.quantity > 1) {
                        cart.updateQuantity(widget.itemKey, widget.quantity - 1);
                      } else {
                        cart.removeItem(widget.itemKey);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('🗑️ Đã xóa sản phẩm khỏi giỏ')),
                        );
                      }
                    },
                  ),
                  Text(
                    '${widget.quantity}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: Theme.of(context).colorScheme.primary,
                    onPressed: () {
                      cart.updateQuantity(widget.itemKey, widget.quantity + 1);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}