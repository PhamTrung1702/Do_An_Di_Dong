// lib/utils/app_constants.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppConstants {
  // Phí và giá trị
  static const double shippingFee = 30000.0;
  static const int minAddressLength = 10;

  // Màu sắc
  static const Color primaryColor = Color(0xFF0D47A1);
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color backgroundColor = Color(0xFFF8FAFF);
  static const Color errorColor = Color(0xFFD32F2F);
  
  // Hàm tiện ích
  static String formatCurrency(double amount) {
    final formatter = NumberFormat("#,##0", "vi_VN");
    return '${formatter.format(amount)}₫';
  }
}