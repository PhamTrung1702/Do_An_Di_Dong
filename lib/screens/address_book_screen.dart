// lib/screens/address_book_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/address_model.dart';
import './edit_address_screen.dart'; 

class AddressBookScreen extends StatefulWidget {
  static const routeName = '/address-book';

  const AddressBookScreen({super.key});

  @override
  State<AddressBookScreen> createState() => _AddressBookScreenState();
}

class _AddressBookScreenState extends State<AddressBookScreen> {
  late Future _addressesFuture;

  @override
  void initState() {
    super.initState();
    // Gọi fetchAddresses khi màn hình được tạo
    _addressesFuture =
        Provider.of<AuthProvider>(context, listen: false).fetchAddresses();
  }

  @override
  Widget build(BuildContext context) {
    // +++ 1. KIỂM TRA XEM CÓ PHẢI Ở CHẾ ĐỘ CHỌN KHÔNG +++
    // Lấy tham số 'arguments' được truyền qua Navigator
    final isSelecting = ModalRoute.of(context)!.settings.arguments as bool? ?? false;
    // --- HẾT PHẦN THÊM ---

    return Scaffold(
      appBar: AppBar(
        title: Text(isSelecting ? 'Chọn địa chỉ' : 'Sổ địa chỉ'),
        actions: [
          // Ẩn nút + nếu đang ở chế độ chọn
          if (!isSelecting)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.of(context).pushNamed(EditAddressScreen.routeName);
              },
            ),
        ],
      ),
      body: FutureBuilder(
        future: _addressesFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('Đã xảy ra lỗi khi tải địa chỉ.'),
            );
          }

          return Consumer<AuthProvider>(
            builder: (ctx, authData, child) => authData.addresses.isEmpty
                ? const Center(
                    child: Text(
                      'Bạn chưa có địa chỉ nào được lưu.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: authData.addresses.length,
                    itemBuilder: (ctx, i) {
                      final Address address = authData.addresses[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(
                            address.fullName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${address.streetAddress}\n${address.phoneNumber}',
                          ),
                          isThreeLine: true,
                          leading: Icon(
                            address.isDefault
                                ? Icons.star
                                : Icons.location_on_outlined,
                            color: address.isDefault
                                ? Colors.amber
                                : Colors.grey,
                          ),
                          
                          // +++ 2. SỬA LOGIC ONTAP VÀ TRAILING +++
                          onTap: isSelecting 
                            ? () {
                                // Nếu đang ở chế độ chọn, nhấn vào là trả về địa chỉ
                                Navigator.of(context).pop(address);
                              } 
                            : null, // Nếu không thì không làm gì khi nhấn
                          
                          trailing: isSelecting 
                            ? const Icon(Icons.arrow_forward_ios) // Hiển thị mũi tên nếu đang chọn
                            : Row( // Hiển thị Sửa/Xóa nếu đang quản lý
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.grey),
                                    onPressed: () {
                                      Navigator.of(context).pushNamed(
                                        EditAddressScreen.routeName,
                                        arguments: address.id, 
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () async {
                                      try {
                                        await Provider.of<AuthProvider>(context,
                                                listen: false)
                                            .deleteAddress(address.id);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Đã xóa địa chỉ.'),
                                          ),
                                        );
                                      } catch (error) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Xóa địa chỉ thất bại: ${error.toString()}',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                          // --- HẾT PHẦN SỬA ---
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}