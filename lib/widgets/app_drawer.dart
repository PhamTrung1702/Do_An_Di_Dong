// lib/screens/app_drawer.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/orders_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/admin_dashboard_screen.dart'; // Sửa import
import '../providers/auth_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Drawer(
      child: Column(
        children: [
          AppBar(
            title: const Text('Xin chào!'),
            automaticallyImplyLeading: false,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.shop_outlined),
            title: const Text('Cửa hàng'),
            // Giữ pushReplacementNamed cho Cửa hàng là đúng
            onTap: () => Navigator.of(context).pushReplacementNamed('/'),
          ),
          const Divider(),

          // +++ 1. SỬA Ở ĐÂY +++
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Tài khoản của tôi'),
            onTap: () {
              Navigator.of(context).pop(); // Đóng drawer
              // Dùng pushNamed (không phải pushReplacementNamed)
              Navigator.of(context).pushNamed(ProfileScreen.routeName);
            },
          ),
          // --- HẾT PHẦN SỬA ---

          const Divider(),

          // +++ 2. SỬA Ở ĐÂY +++
          ListTile(
            leading: const Icon(Icons.payment_outlined),
            title: const Text('Đơn hàng của tôi'),
            onTap: () {
              Navigator.of(context).pop(); // Đóng drawer
              // Dùng pushNamed (không phải pushReplacementNamed)
              Navigator.of(context).pushNamed(OrdersScreen.routeName);
            },
          ),
          // --- HẾT PHẦN SỬA ---

          const Divider(),
          
          if (authProvider.isAdmin)
            // +++ 3. SỬA Ở ĐÂY +++
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Bảng điều khiển Admin'),
              onTap: () {
                Navigator.of(context).pop(); // Đóng drawer
                // Dùng pushNamed (không phải pushReplacementNamed)
                Navigator.of(context).pushNamed(AdminDashboardScreen.routeName);
              },
            ),
          // --- HẾT PHẦN SỬA ---

          const Spacer(), // Đẩy mục Đăng xuất xuống dưới cùng
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacementNamed('/');
              authProvider.logOut();
            },
          ),
        ],
      ),
    );
  }
}