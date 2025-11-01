// lib/providers/theme_provider.dart

import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = true;
  ThemeMode _themeMode = ThemeMode.dark;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _isDarkMode = mode == ThemeMode.dark;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _themeMode = _isDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  ThemeData get themeData {
    // 🎨 Màu sắc chủ đạo sang trọng
    const primaryColor = Color(0xFFC6A664); // Gold Champagne
    const backgroundDark = Color(0xFF0D1B2A); // Deep Navy
    const backgroundLight = Color(0xFFF8F7F3); // Ivory white

    final colorScheme = ColorScheme(
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      primary: primaryColor,
      onPrimary: Colors.white,
      
      // +++ SỬA Ở ĐÂY +++
      // Đổi secondary của DarkMode từ Navy (0xFF1B263B) sang Gold
      secondary: _isDarkMode ? primaryColor : const Color(0xFF1B263B), 
      // --- HẾT PHẦN SỬA ---

      onSecondary: Colors.white,
      error: Colors.redAccent,
      onError: Colors.white,
      surface: _isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
      onSurface: _isDarkMode ? Colors.white70 : Colors.black87,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: _isDarkMode ? backgroundDark : backgroundLight,

      // 🧭 AppBar — tone vàng gold sang trọng (giống ProfileScreen)
appBarTheme: AppBarTheme(
  backgroundColor: _isDarkMode
      ? const Color(0xFF1B263B) // Navy (dark)
      : const Color(0xFF0D1B2A), // Navy (light)
  elevation: 0,
  centerTitle: true,
  titleTextStyle: const TextStyle(
    fontFamily: 'Poppins',
    color: Color(0xFFC6A664), // 🎨 Vàng gold
    fontWeight: FontWeight.bold,
    fontSize: 22,
    letterSpacing: 0.6,
  ),
  iconTheme: const IconThemeData(
    color: Color(0xFFC6A664), // 🎨 Icon vàng gold
  ),
),

      // 🧾 Text
      textTheme: (_isDarkMode ? ThemeData.dark() : ThemeData.light())
          .textTheme
          .copyWith(
            titleLarge: TextStyle(
              color: _isDarkMode ? Colors.white : Colors.black,
              fontWeight: FontWeight.w600,
              fontSize: 22,
            ),
            bodyMedium: TextStyle(
              color: _isDarkMode ? Colors.white70 : Colors.black87,
              fontSize: 15,
            ),
            labelLarge: TextStyle(
              color: _isDarkMode ? primaryColor : const Color(0xFF1B263B),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),

      // ✏️ Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            _isDarkMode ? Colors.white.withOpacity(0.08) : Colors.grey.shade100,
        labelStyle:
            TextStyle(color: _isDarkMode ? Colors.white70 : Colors.black54),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
              color: _isDarkMode ? Colors.white24 : Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
      ),

      // 🔘 Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          elevation: 2,
          shadowColor: primaryColor.withOpacity(0.4),
        ),
      ),

      // 🪪 Card
      cardTheme: CardThemeData(
        color: _isDarkMode
            ? const Color(0xFF1B263B).withOpacity(0.95)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        elevation: _isDarkMode ? 4 : 1,
        margin: const EdgeInsets.all(10),
        shadowColor: primaryColor.withOpacity(0.2),
      ),

      // 💬 Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor:
            _isDarkMode ? const Color(0xFF1B263B) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _isDarkMode ? Colors.white : Colors.black,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 15,
          color: _isDarkMode ? Colors.white70 : Colors.black87,
        ),
      ),

      // 💦 Hiệu ứng chạm
      splashColor: primaryColor.withOpacity(0.15),
      highlightColor: Colors.transparent,

      // 🧍‍♂️ Icon mặc định
      iconTheme: IconThemeData(
        color:
            _isDarkMode ? primaryColor.withOpacity(0.9) : const Color(0xFF1B263B),
      ),
    );
  }
}