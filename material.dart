import 'package:flutter/material.dart';

// Đây là tệp dùng để định nghĩa các hằng số màu sắc và theme chung cho ứng dụng.

class AppTheme {
  // 🎨 Bảng màu hiện đại và sang trọng
  static const Color primaryColor = Color(0xFF0D47A1); // Xanh Navy Đậm
  static const Color accentColor = Color(0xFFFFC107); // Vàng Kim
  static const Color backgroundColor = Color(0xFFF0F4F8); // Xám Trắng nhẹ
  static const Color cardColor = Colors.white; // Màu thẻ sản phẩm
  static const Color textColor = Color(0xFF212121); // Màu chữ chính
  static const Color subtitleColor = Color(0xFF757575); // Màu chữ phụ

  static ThemeData get lightTheme {
    return ThemeData(
      // 1️⃣ Màu sắc cơ bản
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: cardColor,
      useMaterial3: true,

      // 2️⃣ AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        elevation: 4,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),

      // 3️⃣ Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: primaryColor,
      ),

      // 4️⃣ Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: primaryColor, width: 2.0),
        ),
        labelStyle: const TextStyle(color: subtitleColor),
        hintStyle: TextStyle(color: subtitleColor.withOpacity(0.7)),
      ),

      // 5️⃣ Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // 6️⃣ Card (Thẻ sản phẩm)
      cardTheme: const CardThemeData(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16.0)),
        ),
        margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      ),

      // 7️⃣ Text
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        bodyMedium: TextStyle(
          color: textColor,
          fontSize: 14,
        ),
        labelLarge: TextStyle(
          color: subtitleColor,
          fontSize: 12,
        ),
      ),

      // 8️⃣ Icon
      iconTheme: const IconThemeData(
        color: primaryColor,
      ),
    );
  }
}
