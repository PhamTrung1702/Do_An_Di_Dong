// lib/screens/edit_address_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/address_model.dart';
import '../providers/auth_provider.dart';
import '../utils/app_constants.dart';

class EditAddressScreen extends StatefulWidget {
  static const routeName = '/edit-address';

  const EditAddressScreen({super.key});

  @override
  State<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends State<EditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  var _isLoading = false;
  var _isInit = true; // Biến để kiểm tra lần khởi tạo đầu tiên
  var _editedAddress = Address(
    id: '',
    fullName: '',
    phoneNumber: '',
    streetAddress: '',
    isDefault: false,
  );

  @override
  void didChangeDependencies() {
    if (_isInit) {
      final addressId = ModalRoute.of(context)?.settings.arguments as String?;
      if (addressId != null) {
        // Nếu có addressId, là đang sửa địa chỉ
        final existingAddress = Provider.of<AuthProvider>(context, listen: false)
            .addresses
            .firstWhere((addr) => addr.id == addressId);
        _editedAddress = existingAddress;
      }
      _isInit = false;
    }
    super.didChangeDependencies();
  }

  Future<void> _saveForm() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (_editedAddress.id.isEmpty) {
        // Thêm mới
        await authProvider.addAddress(_editedAddress);
      } else {
        // Cập nhật
        await authProvider.updateAddress(_editedAddress);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Đã xảy ra lỗi!'),
            content: Text('Không thể lưu địa chỉ: ${error.toString()}'),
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        // +++ SỬA APPBAR +++
        title: Text(
          _editedAddress.id.isEmpty ? 'Thêm Địa chỉ mới' : 'Sửa Địa chỉ',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: isDarkMode ? Colors.amberAccent : const Color(0xFF1B263B),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.amberAccent : const Color(0xFF1B263B),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveForm,
          ),
        ],
        // --- HẾT SỬA APPBAR ---
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0), // Tăng padding tổng thể
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Họ và Tên
                      TextFormField(
                        initialValue: _editedAddress.fullName,
                        decoration: _buildInputDecoration(
                          labelText: 'Họ và Tên',
                          prefixIcon: Icons.person_outline,
                          isDarkMode: isDarkMode,
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Vui lòng nhập họ và tên.'
                            : null,
                        onSaved: (value) {
                          _editedAddress = _editedAddress.copyWith(fullName: value);
                        },
                        style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                      ),
                      const SizedBox(height: 20), // Tăng khoảng cách

                      // Số điện thoại
                      TextFormField(
                        initialValue: _editedAddress.phoneNumber,
                        decoration: _buildInputDecoration(
                          labelText: 'Số điện thoại',
                          prefixIcon: Icons.phone_outlined,
                          isDarkMode: isDarkMode,
                        ),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập số điện thoại.';
                          }
                          if (!RegExp(r'^\d{10,11}$').hasMatch(value)) {
                            return 'Số điện thoại không hợp lệ.';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _editedAddress = _editedAddress.copyWith(phoneNumber: value);
                        },
                        style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                      ),
                      const SizedBox(height: 20), // Tăng khoảng cách

                      // Địa chỉ chi tiết
                      TextFormField(
                        initialValue: _editedAddress.streetAddress,
                        decoration: _buildInputDecoration(
                          labelText: 'Địa chỉ chi tiết',
                          hintText: 'VD: Số nhà, Tên đường, Phường/Xã, Quận/Huyện, Tỉnh/Thành phố',
                          prefixIcon: Icons.home_outlined,
                          isDarkMode: isDarkMode,
                        ),
                        maxLines: 3, // Tăng số dòng hiển thị
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập địa chỉ chi tiết.';
                          }
                          if (value.length < AppConstants.minAddressLength) {
                            return 'Địa chỉ quá ngắn (tối thiểu ${AppConstants.minAddressLength} ký tự).';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _editedAddress = _editedAddress.copyWith(streetAddress: value);
                        },
                        style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                      ),
                      const SizedBox(height: 20), // Tăng khoảng cách

                      // Đặt làm địa chỉ mặc định
                      SwitchListTile(
                        title: Text(
                          'Đặt làm địa chỉ mặc định',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white : Colors.black87,
                            fontSize: 16,
                          ),
                        ),
                        value: _editedAddress.isDefault,
                        onChanged: (newValue) {
                          setState(() {
                            _editedAddress = _editedAddress.copyWith(isDefault: newValue);
                          });
                        },
                        activeColor: AppConstants.primaryColor,
                        tileColor: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  // Hàm helper để tạo InputDecoration đồng nhất
  InputDecoration _buildInputDecoration({
    required String labelText,
    String? hintText,
    required IconData prefixIcon,
    required bool isDarkMode,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      labelStyle: TextStyle(
        color: isDarkMode ? Colors.white70 : Colors.black54,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(prefixIcon, color: AppConstants.primaryColor),
      filled: true,
      fillColor: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppConstants.primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}