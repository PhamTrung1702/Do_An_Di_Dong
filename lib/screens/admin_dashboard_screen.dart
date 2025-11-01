// lib/screens/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import './user_products_screen.dart';
import './admin_orders_screen.dart';
import './admin_reports_screen.dart'; // <-- 1. IMPORT MÀN HÌNH MỚI

class AdminDashboardScreen extends StatelessWidget {
  static const routeName = '/admin-dashboard';

  const AdminDashboardScreen({super.key});

  Widget _buildDashboardItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String routeName,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(routeName),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Theme.of(context).primaryColor),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng điều khiển Admin'),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        children: [
          _buildDashboardItem(
            context: context,
            icon: Icons.edit_note,
            title: 'Quản lý Sản phẩm',
            routeName: UserProductsScreen.routeName,
          ),
          _buildDashboardItem(
            context: context,
            icon: Icons.list_alt,
            title: 'Quản lý Đơn hàng',
            routeName: AdminOrdersScreen.routeName,
          ),

          // +++ 2. THÊM MỤC BÁO CÁO +++
          _buildDashboardItem(
            context: context,
            icon: Icons.bar_chart_outlined, // Icon cho báo cáo
            title: 'Báo cáo thống kê',
            routeName: AdminReportsScreen.routeName, // Route mới
          ),
          // --- HẾT PHẦN THÊM ---
        ],
      ),
    );
  }
}