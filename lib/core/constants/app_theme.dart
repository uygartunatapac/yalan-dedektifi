import 'package:flutter/material.dart';

/// Sorgu odası atmosferli koyu tema
class AppTheme {
  AppTheme._();

  // ─── Renk Paleti ───
  static const Color navyBlack = Color(0xFF0D1117);
  static const Color _darkNavy = Color(0xFF161B22);
  static const Color _charcoal = Color(0xFF1C2333);
  static const Color _slateGrey = Color(0xFF2D333B);
  static const Color _mutedGrey = Color(0xFF8B949E);

  static const Color policeBlue = Color(0xFF1E88E5);
  static const Color policeBlueDark = Color(0xFF1565C0);
  static const Color warningRed = Color(0xFFEF5350);
  static const Color warningRedDark = Color(0xFFD32F2F);
  static const Color successGreen = Color(0xFF66BB6A);
  static const Color stressOrange = Color(0xFFFFA726);

  // ─── Sorgu Odası Teması ───
  static ThemeData get interrogationTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: navyBlack,
      colorScheme: const ColorScheme.dark(
        primary: policeBlue,
        onPrimary: Colors.white,
        primaryContainer: policeBlueDark,
        onPrimaryContainer: Colors.white,
        secondary: stressOrange,
        onSecondary: Colors.black,
        surface: _darkNavy,
        onSurface: Colors.white,
        onSurfaceVariant: _mutedGrey,
        error: warningRed,
        onError: Colors.white,
        surfaceContainerHighest: _charcoal,
      ),

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color: _charcoal,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: _charcoal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(
          color: Colors.grey.shade300,
          fontSize: 15,
          height: 1.5,
        ),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _slateGrey,
        hintStyle: TextStyle(color: Colors.grey.shade600),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
      ),

      // TextButton
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: policeBlue),
      ),

      // IconButton
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: Colors.white,
        ),
      ),

      // Progress indicator
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: policeBlue,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: _slateGrey.withValues(alpha: 0.5),
      ),
    );
  }
}
