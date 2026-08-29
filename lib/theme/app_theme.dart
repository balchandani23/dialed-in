import 'package:flutter/material.dart';

class AppTheme {
  // Palette: Specialty Coffee Roastery Aesthetic
  static const Color background = Color(0xFFF7F3EE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardSubtle = Color(0xFFECE4DA);
  static const Color cardAccent = Color(0xFFDFD3C3);
  static const Color primaryEspresso = Color(0xFF2E1C14);
  static const Color caramel = Color(0xFF9E6B43);
  static const Color steamGrey = Color(0xFF8C827A);
  static const Color borderSubtle = Color(0xFFE5DDD3);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primaryEspresso,
        secondary: caramel,
        surface: surface,
      ),
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: primaryEspresso),
      ),
    );
  }
}