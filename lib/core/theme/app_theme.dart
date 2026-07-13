// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // === DARK GLASSMORPHISM PALETTE ===
  static const Color primaryColor = Color(0xFF6C63FF);    // Indigo / tím chính
  static const Color secondaryColor = Color(0xFF48CAE4);  // Cyan phụ
  static const Color accentGreen = Color(0xFF06D6A0);     // Xanh lá accent

  // Background gradient stops
  static const Color bgDeep1 = Color(0xFF0F0C29);
  static const Color bgDeep2 = Color(0xFF302B63);
  static const Color bgDeep3 = Color(0xFF24243E);

  // Glass surface colors
  static const Color glassSurface = Color(0x0DFFFFFF);     // rgba(255,255,255,0.05)
  static const Color glassCard = Color(0x14FFFFFF);        // rgba(255,255,255,0.08)
  static const Color glassBorder = Color(0x1FFFFFFF);      // rgba(255,255,255,0.12)

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0x99FFFFFF);    // 60% white
  static const Color textMuted = Color(0x40FFFFFF);        // 25% white

  // Semantic colors
  static const Color success = Color(0xFF06D6A0);
  static const Color warning = Color(0xFFFFB703);
  static const Color error = Color(0xFFEF476F);
  static const Color info = Color(0xFF48CAE4);

  /// Dark Glassmorphism Theme (default)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: bgDeep1,
      cardColor: glassCard,

      cardTheme: CardThemeData(
        color: glassCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: glassBorder),
        ),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),

      dividerColor: glassBorder,
      dividerTheme: const DividerThemeData(color: glassBorder, thickness: 1),

      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: textMuted),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        labelLarge: TextStyle(color: textPrimary),
      ),

      iconTheme: const IconThemeData(color: textSecondary),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glassSurface,
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF1A1730),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: glassBorder),
        ),
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(color: textSecondary),
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(const Color(0xFF1A1730)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: glassBorder),
            ),
          ),
        ),
      ),

      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        surface: bgDeep1,
        primary: primaryColor,
        secondary: secondaryColor,
        error: error,
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: const Color(0xFF1A1730),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: glassBorder),
        ),
        textStyle: const TextStyle(color: textPrimary),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1A1730),
        contentTextStyle: const TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      dataTableTheme: const DataTableThemeData(
        headingTextStyle: TextStyle(color: textSecondary, fontWeight: FontWeight.w600, fontSize: 13),
        dataTextStyle: TextStyle(color: textPrimary, fontSize: 14),
      ),
    );
  }

  /// Light Theme (fallback, not primary)
  static ThemeData get lightTheme => darkTheme;
}
