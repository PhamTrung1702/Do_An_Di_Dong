// lib/screens/admin_orders_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/orders_provider.dart';
import '../models/order_model.dart';
import '../utils/app_constants.dart';
// +++ THÊM CÁC IMPORT SAU +++
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/products_provider.dart';
import '../models/product_model.dart';
// --- HẾT PHẦN THÊM ---


class AdminOrdersScreen extends StatelessWidget {
  static const routeName = '/admin-orders';

  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Đơn hàng'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm đơn hàng...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) {
                // Implement filter logic here
              },
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: Provider.of<OrdersProvider>(context, listen: false).fetchAllOrders(),
              builder: (ctx, AsyncSnapshot<List<OrderModel>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } 
                
                if (snapshot.error != null) {
                  return Center(child: Text('Lỗi tải đơn hàng: ${snapshot.error}'));
                }

                if (snapshot.data == null || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Không có đơn hàng nào.'));
                }

                final orders = snapshot.data!;
                
                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (ctx, i) => AdminOrderItem(orders[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminOrderItem extends StatefulWidget {
  final OrderModel order;
  const AdminOrderItem(this.order, {super.key});

  @override
  State<AdminOrderItem> createState() => _AdminOrderItemState();
}

class _AdminOrderItemState extends State<AdminOrderItem> {
  String _currentStatus = '';
  var _isLoading = false;

  String _mapStatusToVietnamese(String status) {
    switch (status) {
      case 'Pending':
        return 'Đang chờ xử lý';
      case 'Processing':
        return 'Đang xử lý';
      case 'Shipped':
        return 'Đang vận chuyển';
      case 'Delivered':
        return 'Đã giao hàng';
      case 'Cancelled':
        return 'Đã hủy';
      default: 
        return status;
    }
  }

  @override
  void initState() {
    _currentStatus = _mapStatusToVietnamese(widget.order.status);
    super.initState();
  }

  final List<String> _statusOptions = [
    'Đang chờ xử lý', 
    'Đang xử lý', 
    'Đang vận chuyển', 
    'Đã giao hàng', 
    'Đã hủy'
  ];
  
  Future<void> _updateStatus(String? newStatus) async {
    if (newStatus == null || newStatus == _currentStatus) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await Provider.of<OrdersProvider>(context, listen: false).updateOrderStatus(
        widget.order.id, 
        widget.order.userId, 
        newStatus,
      );
      
      setState(() {
        _currentStatus = newStatus;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cập nhật trạng thái thành "$newStatus"')),
      );

    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi cập nhật: ${e.toString()}')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
      case 'Đang chờ xử lý': 
        return Colors.orange;
      case 'Processing':
      case 'Đang xử lý': 
        return Colors.blue;
      case 'Shipped':
      case 'Đang vận chuyển': 
        return Colors.lightGreen;
      case 'Delivered':
      case 'Đã giao hàng': 
        return Colors.green;
      case 'Cancelled':
      case 'Đã hủy': 
        return Colors.red;
      default: 
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // +++ THÊM PROVIDER ĐỂ LẤY ẢNH +++
    final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
    final theme = Theme.of(context);
    // --- HẾT PHẦN THÊM ---

    return Card(
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Đơn hàng: ${widget.order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Tổng tiền: ${AppConstants.formatCurrency(widget.order.amount)}'),
            Text('Người dùng: ${widget.order.userId.substring(0, 8)}...'),
            Text('Ngày đặt: ${widget.order.dateTime.toLocal().toString().split(' ')[0]}'),
            const Divider(),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Trạng thái: ', style: TextStyle(fontWeight: FontWeight.w600)),
                    Chip(
                      label: Text(_currentStatus, style: TextStyle(color: Colors.white)),
                      backgroundColor: _getStatusColor(_currentStatus),
                    ),
                  ],
                ),
                
                _isLoading 
                  ? const CircularProgressIndicator()
                  : DropdownButton<String>(
                      value: _currentStatus,
                      icon: const Icon(Icons.arrow_downward),
                      elevation: 16,
                      style: TextStyle(color: Theme.of(context).primaryColor),
                      underline: Container(height: 2, color: Theme.of(context).primaryColor),
                      onChanged: _updateStatus,
                      items: _statusOptions.map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
              ],
            ),
            
            ExpansionTile(
              title: Text('Chi tiết ${widget.order.products.length} sản phẩm'),
              children: widget.order.products.map((prod) {
                // Lấy ảnh từ provider
                ProductModel? product;
                try {
                  product = productsProvider.findById(prod.productId);
                } catch (e) {
                  product = null; 
                }
                final imageUrl = product?.imageUrl;

                return ListTile(
                  // +++ SỬA Ở ĐÂY: THAY "1x" BẰNG ẢNH +++
                  leading: CircleAvatar(
                    radius: 25, 
                    backgroundColor: theme.colorScheme.surfaceVariant,
                    backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                        ? CachedNetworkImageProvider(imageUrl)
                        : null,
                    child: (imageUrl == null || imageUrl.isEmpty)
                        ? Text('${prod.quantity}x') // Fallback về "1x"
                        : null,
                  ),
                  // --- HẾT PHẦN SỬA ---
                  title: Text(prod.title),
                  trailing: Text(AppConstants.formatCurrency(prod.price)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}