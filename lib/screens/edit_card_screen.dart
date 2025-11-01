// lib/screens/edit_card_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/card_model.dart';
import '../providers/auth_provider.dart';

class EditCardScreen extends StatefulWidget {
  static const routeName = '/edit-card';

  const EditCardScreen({super.key});

  @override
  State<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends State<EditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  var _isLoading = false;

  var _newCard = CardModel(
    id: '',
    cardHolderName: '',
    cardNumber: '',
    expiryDate: '',
  );

  // Thêm biến để lưu CVV (Chỉ cho demo)
  String? _cvv; 

  Future<void> _saveForm() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // Chỉ hỗ trợ thêm mới
      await authProvider.addCard(_newCard);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Đã xảy ra lỗi!'),
            content: Text('Không thể lưu thẻ: ${error.toString()}'),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm thẻ mới'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveForm,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Tên chủ thẻ
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'Tên chủ thẻ (Viết hoa, không dấu)'),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            (value == null || value.isEmpty)
                                ? 'Vui lòng nhập tên chủ thẻ.'
                                : null,
                        onSaved: (value) {
                          _newCard =
                              _newCard.copyWith(cardHolderName: value);
                        },
                      ),
                      
                      // +++ 1. THÊM KHOẢNG CÁCH +++
                      const SizedBox(height: 16), 

                      // Số thẻ
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'Số thẻ (16 số)'),
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập số thẻ.';
                          }
                          if (value.length != 16) {
                            return 'Số thẻ phải có 16 chữ số.';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _newCard =
                              _newCard.copyWith(cardNumber: value);
                        },
                      ),
                      
                      // +++ 1. THÊM KHOẢNG CÁCH +++
                      const SizedBox(height: 16), 

                      // Ngày hết hạn và CVV
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                  labelText: 'Ngày hết hạn (MM/YY)',
                                  hintText: 'VD: 09/28'),
                              textInputAction: TextInputAction.next, // Chuyển sang CVV
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                // +++ 2. SỬA LỖI FORMATTER +++
                                // Xóa FilteringTextInputFormatter.digitsOnly
                                // Xóa LengthLimitingTextInputFormatter(4)
                                LengthLimitingTextInputFormatter(5), // Giới hạn tổng là 5 (MM/YY)
                                _ExpiryDateInputFormatter(), // Lớp format tùy chỉnh mới
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Vui lòng nhập ngày hết hạn.';
                                }
                                // Validator phải khớp 100% với format (MM/YY)
                                if (value.length != 5 || !RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(value)) {
                                  return 'Định dạng phải là MM/YY (VD: 09/28).';
                                }
                                
                                // Kiểm tra thẻ đã hết hạn chưa
                                final parts = value.split('/');
                                final month = int.tryParse(parts[0]);
                                final year = int.tryParse(parts[1]);
                                
                                if (month == null || year == null) {
                                  return 'Ngày không hợp lệ.';
                                }

                                final now = DateTime.now();
                                final currentYear = now.year % 100; // Lấy 2 số cuối của năm
                                final currentMonth = now.month;

                                if (year < currentYear || (year == currentYear && month < currentMonth)) {
                                  return 'Thẻ đã hết hạn.';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                _newCard =
                                    _newCard.copyWith(expiryDate: value);
                              },
                            ),
                          ),
                          const SizedBox(width: 16), // Khoảng cách giữa 2 trường

                          // +++ 3. THÊM TRƯỜNG CVV +++
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'CVV/CVC',
                                hintText: '123',
                              ),
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done, // Trường cuối cùng
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4), // Tối đa 4 số
                              ],
                              obscureText: true, // Ẩn CVV
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Vui lòng nhập CVV.';
                                }
                                if (value.length < 3) {
                                  return 'CVV không hợp lệ.';
                                }
                                return null;
                              },
                              onSaved: (value) {
                                // Lưu CVV vào biến tạm (không lưu vào DB vì demo)
                                _cvv = value; 
                              },
                            ),
                          ),
                          // --- HẾT PHẦN THÊM CVV ---
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Icon(Icons.lock, color: Colors.grey.shade600, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                // Cập nhật thông báo
                                'Thông tin thẻ của bạn được bảo mật (CVV không được lưu trữ).',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

// +++ 2. LỚP FORMATTER ĐÃ SỬA LỖI +++
// Lớp này sẽ tự động thêm '/' và chỉ cho phép nhập số
class _ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {

    // Lấy text mới và chỉ giữ lại số
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Giới hạn chỉ 4 số (MMYY)
    if (newText.length > 4) {
      newText = newText.substring(0, 4);
    }

    String formattedText = '';
    
    if (newText.length > 2) {
      // Nếu là '122' -> '12/2'
      // Nếu là '1225' -> '12/25'
      formattedText = '${newText.substring(0, 2)}/${newText.substring(2)}';
    } else if (newText.length == 2) {
      // Nếu là '12'
      // Kiểm tra xem người dùng có đang xóa (ví dụ: '12/' -> '12')
      if (oldValue.text.length == 3 && oldValue.text.endsWith('/')) {
         formattedText = newText; // Giữ nguyên '12'
      } else {
         formattedText = '$newText/'; // Tự động thêm '/'
      }
    } else {
      // '1'
      formattedText = newText;
    }

    // Tính toán vị trí con trỏ mới
    int selectionIndex = formattedText.length;

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}