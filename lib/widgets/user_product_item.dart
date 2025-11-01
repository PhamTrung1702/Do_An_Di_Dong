// lib/widgets/user_product_item.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/products_provider.dart';
import '../screens/edit_product_screen.dart';

class UserProductItem extends StatelessWidget {
  final String id;
  final String title;
  final String imageUrl;

  const UserProductItem({
    super.key,
    required this.id,
    required this.title,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    // Dùng ScaffoldMessenger.of(context) để hiển thị SnackBar
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    return ListTile(
      title: Text(title),
      leading: CircleAvatar(
        backgroundImage: NetworkImage(imageUrl),
      ),
      trailing: SizedBox(
        width: 100,
        child: Row(
          children: [
            // Nút Sửa
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // Chuyển đến màn hình sửa, truyền ID sản phẩm
                Navigator.of(context).pushNamed(
                  EditProductScreen.routeName,
                  arguments: id,
                );
              },
              color: Theme.of(context).colorScheme.primary,
            ),
            // Nút Xóa
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                try {
                  // Gọi phương thức xóa
                  await Provider.of<ProductsProvider>(context, listen: false)
                      .deleteProduct(id);
                  // Hiển thị SnackBar thành công
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Xóa sản phẩm thành công!', textAlign: TextAlign.center),
                    ),
                  );
                } catch (error) {
                  // Hiển thị SnackBar lỗi
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('Xóa thất bại! ${error.toString()}', textAlign: TextAlign.center),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
              color: Theme.of(context).colorScheme.error,
            ),
          ],
        ),
      ),
    );
  }
}