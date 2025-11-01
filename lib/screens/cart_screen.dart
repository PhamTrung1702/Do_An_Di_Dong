// lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_widget.dart';
import './checkout_screen.dart';
import '../utils/app_constants.dart';

class CartScreen extends StatelessWidget {
  static const routeName = '/cart';

  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, 
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Giỏ hàng của bạn',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: theme.colorScheme.primary, 
            letterSpacing: 0.5,
          ),
        ),
        iconTheme: IconThemeData(
          color: theme.colorScheme.primary, 
        ),
      ),
      body: Column(
        children: [
          _buildTotalCard(context, cart), 
          Expanded(
            child: _buildCartList(context, cart),
          ),
        ],
      ),
      bottomNavigationBar: cart.items.isNotEmpty
          ? _buildCheckoutSection(context, cart)
          : null,
    );
  }

  Widget _buildTotalCard(BuildContext context, CartProvider cart) {
    final theme = Theme.of(context);
    
    return Card(
      color: theme.cardColor, 
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      shadowColor: Colors.black.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_cart, color: theme.colorScheme.primary), // Dùng màu theme
                const SizedBox(width: 8),
                Text(
                  'Tổng sản phẩm (${cart.itemCount} SP):',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface, 
                  ),
                ),
              ],
            ),
            
            // +++ SỬA Ở ĐÂY: Xóa Chip, thay bằng Text +++
            Text(
              AppConstants.formatCurrency(cart.totalAmount),
              style: TextStyle(
                color: theme.colorScheme.primary, // Dùng màu Vàng Gold
                fontWeight: FontWeight.bold,
                fontSize: 18, // Tăng kích thước
              ),
            ),
            // --- HẾT PHẦN SỬA ---
          ],
        ),
      ),
    );
  }

  Widget _buildCartList(BuildContext context, CartProvider cart) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: cart.items.isEmpty
          ? _buildEmptyCart(context)
          : _buildCartItems(cart),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      key: const ValueKey('empty'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey[700]!, 
            highlightColor: Colors.grey[600]!, 
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Giỏ hàng trống 😢',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.shopping_bag),
            label: const Text('Tiếp tục mua sắm'),
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItems(CartProvider cart) {
    final cartItemsList = cart.items.entries.toList();
    return ListView.builder(
      key: const ValueKey('list'),
      itemCount: cartItemsList.length,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemBuilder: (ctx, i) {
        final itemEntry = cartItemsList[i];
        final item = itemEntry.value;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: CartItemWidget(
            id: item.id,
            itemKey: itemEntry.key,
            productId: item.productId,
            price: item.price,
            quantity: item.quantity,
            title: item.title,
            imageUrl: item.imageUrl, 
          ),
        );
      },
    );
  }

  Widget _buildCheckoutSection(BuildContext context, CartProvider cart) {
    final finalTotal = cart.totalAmount + AppConstants.shippingFee;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor, 
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSummaryRow(
            context, 
            'Tạm tính:',
            AppConstants.formatCurrency(cart.totalAmount),
          ),
          const SizedBox(height: 4),
          _buildSummaryRow(
            context, 
            'Phí vận chuyển:',
            AppConstants.formatCurrency(AppConstants.shippingFee),
          ),
          const Divider(height: 20),
          _buildSummaryRow(
            context, 
            'Tổng cộng:',
            AppConstants.formatCurrency(finalTotal),
            isTotal: true,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushNamed(CheckoutScreen.routeName);
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC6A664), // gold
                    Color(0xFF1B263B), // navy
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'TIẾN HÀNH THANH TOÁN',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, String title, String value, {bool isTotal = false}) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? theme.colorScheme.primary : theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}