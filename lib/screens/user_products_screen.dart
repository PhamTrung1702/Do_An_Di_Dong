// lib/screens/user_products_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/products_provider.dart';
import '../widgets/app_drawer.dart';
import './edit_product_screen.dart';
import '../widgets/user_product_item.dart'; // Import widget mới

class UserProductsScreen extends StatelessWidget {
  static const routeName = '/user-products';

  const UserProductsScreen({super.key});

  // Phương thức tải lại/refresh sản phẩm của người dùng hiện tại
  Future<void> _refreshProducts(BuildContext context) async {
    try {
      // Truyền 'true' để chỉ tải sản phẩm do user hiện tại (Admin) tạo ra.
      await Provider.of<ProductsProvider>(context, listen: false).fetchProducts(true);
    } catch (error) {
      // Xử lý lỗi nếu cần
      debugPrint('Lỗi khi làm mới sản phẩm: $error');
      // Chúng ta có thể throw lại lỗi để FutureBuilder bắt, nhưng ở đây ta dùng RefreshIndicator
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dùng FutureBuilder để tải dữ liệu ban đầu
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Sản phẩm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).pushNamed(EditProductScreen.routeName);
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: FutureBuilder(
        // Gọi hàm refresh Products, đảm bảo chỉ chạy một lần khi initState
        future: _refreshProducts(context),
        builder: (ctx, snapshot) => 
            // 1. Đang tải dữ liệu ban đầu
            snapshot.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                // 2. Tải xong, hiển thị RefreshIndicator và danh sách
                : RefreshIndicator(
                    onRefresh: () => _refreshProducts(context),
                    // Dùng Consumer bên trong để chỉ re-build phần ListView khi dữ liệu thay đổi
                    child: Consumer<ProductsProvider>(
                      builder: (ctx, productsData, _) => Padding(
                        padding: const EdgeInsets.all(8),
                        child: productsData.items.isEmpty 
                            ? const Center(child: Text('Chưa có sản phẩm nào được tạo!'))
                            : ListView.builder(
                                itemCount: productsData.items.length,
                                itemBuilder: (_, i) => Column(
                                  children: [
                                    UserProductItem(
                                      id: productsData.items[i].id,
                                      title: productsData.items[i].title,
                                      imageUrl: productsData.items[i].imageUrl,
                                    ),
                                    const Divider(),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
      ),
    );
  }
}