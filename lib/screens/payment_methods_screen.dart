// lib/screens/payment_methods_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/card_model.dart';
import './edit_card_screen.dart'; // Màn hình sẽ tạo ở bước 3

class PaymentMethodsScreen extends StatefulWidget {
  static const routeName = '/payment-methods';

  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  late Future _cardsFuture;

  @override
  void initState() {
    super.initState();
    // Gọi fetchCards khi màn hình được tạo
    _cardsFuture =
        Provider.of<AuthProvider>(context, listen: false).fetchCards();
  }

  // Hàm tạo icon cho loại thẻ
  IconData _getCardIcon(String brand) {
    if (brand == 'Visa') return Icons.credit_card; // Có thể dùng logo Visa xịn hơn
    if (brand == 'Mastercard') return Icons.credit_card; // Có thể dùng logo MC xịn hơn
    return Icons.credit_card_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý thẻ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Mở trang thêm thẻ mới
              Navigator.of(context).pushNamed(EditCardScreen.routeName);
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: _cardsFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('Đã xảy ra lỗi khi tải danh sách thẻ.'),
            );
          }

          return Consumer<AuthProvider>(
            builder: (ctx, authData, child) => authData.cards.isEmpty
                ? const Center(
                    child: Text(
                      'Bạn chưa lưu thẻ nào.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: authData.cards.length,
                    itemBuilder: (ctx, i) {
                      final CardModel card = authData.cards[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(
                            '**** **** **** ${card.last4Digits}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Text(
                            'Hết hạn: ${card.expiryDate}\n${card.cardHolderName}',
                          ),
                          isThreeLine: true,
                          leading: Icon(
                            _getCardIcon(card.cardBrand),
                            color: Theme.of(context).colorScheme.primary,
                            size: 40,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              // Logic Xóa Thẻ
                              try {
                                await Provider.of<AuthProvider>(context,
                                        listen: false)
                                    .deleteCard(card.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Đã xóa thẻ.'),
                                  ),
                                );
                              } catch (error) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Xóa thẻ thất bại: ${error.toString()}',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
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