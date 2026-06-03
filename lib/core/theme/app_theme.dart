import 'package:flutter/material.dart';

class AppTheme {
  // Vibrant Accessible Color Palettes (AA Standards compliant)
  static const Color primaryBlue = Color(0xFF0747A6);
  static const Color successGreen = Color(0xFF00875A);
  static const Color alertRed = Color(0xFFDE350B);
  static const Color softAmber = Color(0xFFFFAB00);
  static const Color lightBg = Color(0xFFF4F6F9);
  static const Color darkText = Color(0xFF172B4D);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: successGreen,
        error: alertRed,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: lightBg,
      
      // Accessible Big Typography
      textTheme: const TextTheme(
        headlineLarge: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: darkText,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: darkText,
        ),
        bodyLarge: TextStyle(
          fontSize: 18, // Generous standard reading font
          fontWeight: FontWeight.normal,
          color: darkText,
        ),
        bodyMedium: TextStyle(
          fontSize: 16,
          color: Colors.black87,
        ),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),

      // Touch friendly Button sizing
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56), // Large >=48px touch targets
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      colorScheme: const ColorScheme.dark(
        primary: primaryBlue,
        secondary: successGreen,
        error: alertRed,
      ),
    );
  }
}
