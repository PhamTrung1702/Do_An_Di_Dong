// lib/screens/orders_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_item.dart'; // Đảm bảo import đúng file widget
import '../widgets/app_drawer.dart';

class OrdersScreen extends StatelessWidget {
  static const routeName = '/orders';

  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng của bạn'),
      ),
      drawer: const AppDrawer(),
      body: FutureBuilder(
        future: Provider.of<OrdersProvider>(context, listen: false).fetchOrders(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
             return Center(
              child: Text(
                'Không thể tải đơn hàng!\n${snapshot.error}', 
                textAlign: TextAlign.center,
              ),
            );
          } else {
            return Consumer<OrdersProvider>(
              builder: (ctx, orderData, child) => orderData.orders.isEmpty
                  ? const Center(
                      child: Text('Bạn chưa có đơn hàng nào.'),
                    )
                  : ListView.builder(
                      itemCount: orderData.orders.length,
                      // +++ SỬA LỖI Ở ĐÂY +++
                      // Thêm tham số 'order:'
                      itemBuilder: (ctx, i) => OrderItemWidget(order: orderData.orders[i]),
                      // --- HẾT PHẦN SỬA ---
                    ),
            );
          }
        },
      ),
    );
  }
}