// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import './orders_screen.dart';
import './address_book_screen.dart';
import './payment_methods_screen.dart'; // <-- 1. IMPORT MÀN HÌNH MỚI

class ProfileScreen extends StatelessWidget {
  static const routeName = '/profile';
  const ProfileScreen({super.key});

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Tài khoản của tôi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: themeProvider.isDarkMode
                ? [const Color(0xFF0D1B2A), const Color(0xFF1B263B)]
                : [Colors.white, const Color(0xFFF8F7F3)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 80),

                        // Ảnh đại diện + email
                        Column(
                          children: [
                            const CircleAvatar(
                              radius: 45,
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.person,
                                  size: 55, color: Colors.grey),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              user?.email ?? 'Không có email',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        // Chuyển giao diện
                        Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 4,
                          shadowColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.15),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 18),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Giao diện',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey),
                                ),
                                Row(
                                  children: [
                                    AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 600),
                                      transitionBuilder: (child, anim) =>
                                          RotationTransition(
                                              turns: anim, child: child),
                                      child: IconButton(
                                        key: ValueKey(themeProvider.isDarkMode),
                                        iconSize: 30,
                                        icon: Icon(
                                          themeProvider.isDarkMode
                                              ? Icons.wb_sunny_rounded
                                              : Icons.nightlight_round_rounded,
                                          color: themeProvider.isDarkMode
                                              ? Colors.amberAccent
                                              : Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                        ),
                                        onPressed: () {
                                          themeProvider.toggleTheme();
                                        },
                                      ),
                                    ),
                                    Text(
                                      themeProvider.isDarkMode ? 'Tối' : 'Sáng',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Các tùy chọn
                        Card(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              _buildListTile(
                                context,
                                icon: Icons.receipt_long_outlined,
                                title: 'Lịch sử đơn hàng',
                                onTap: () {
                                  Navigator.of(context)
                                      .pushNamed(OrdersScreen.routeName);
                                },
                              ),
                              const Divider(indent: 16, endIndent: 16),
                              _buildListTile(
                                context,
                                icon: Icons.location_on_outlined,
                                title: 'Sổ địa chỉ',
                                onTap: () {
                                  Navigator.of(context)
                                      .pushNamed(AddressBookScreen.routeName);
                                },
                              ),

                              // +++ 2. THÊM MỤC QUẢN LÝ THẺ +++
                              const Divider(indent: 16, endIndent: 16),
                              _buildListTile(
                                context,
                                icon: Icons.credit_card_outlined,
                                title: 'Quản lý thẻ',
                                onTap: () {
                                  Navigator.of(context)
                                      .pushNamed(PaymentMethodsScreen.routeName);
                                },
                              ),
                              // --- HẾT PHẦN THÊM ---

                              const Divider(indent: 16, endIndent: 16),
                              _buildListTile(
                                context,
                                icon: Icons.lock_reset_outlined,
                                title: 'Đổi mật khẩu',
                                onTap: () {
                                  if (user?.email != null) {
                                    authProvider.resetPassword(user!.email!);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Đã gửi email đổi mật khẩu.')),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Đăng xuất
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 20),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.logout),
                              label: const Text('ĐĂNG XUẤT'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () {
                                authProvider.logOut();
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                    '/', (route) => false);
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}