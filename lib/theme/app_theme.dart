import 'package:flutter/material.dart';

class SakuraColors {
  // Фоны
  static const bg = Color(0xFF0D0D0F);
  static const surface = Color(0xFF161618);
  static const card = Color(0xFF1E1E22);
  static const cardAlt = Color(0xFF242428);

  // Акценты сакуры
  static const pink = Color(0xFFE891B0);
  static const pinkLight = Color(0xFFF2B8CC);
  static const lavender = Color(0xFFB39DDB);
  static const lavenderLight = Color(0xFFCFB8F0);
  static const rose = Color(0xFFD4698A);

  // Текст
  static const textPrimary = Color(0xFFF5F0F3);
  static const textSecondary = Color(0xFF9E9AA8);
  static const textHint = Color(0xFF5A5660);

  // Статусы
  static const success = Color(0xFF6FCF97);
  static const error = Color(0xFFEB5757);
  static const warning = Color(0xFFF2994A);

  // Градиент для карточки баланса
  static const gradientStart = Color(0xFF2A1A2E);
  static const gradientEnd = Color(0xFF1A1A2E);
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SakuraColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: SakuraColors.pink,
        secondary: SakuraColors.lavender,
        surface: SakuraColors.surface,
        error: SakuraColors.error,
      ),
      cardTheme: CardThemeData(
        color: SakuraColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SakuraColors.bg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: SakuraColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: SakuraColors.textPrimary),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: SakuraColors.textPrimary,
          fontSize: 42,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
        ),
        titleLarge: TextStyle(
          color: SakuraColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: SakuraColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: SakuraColors.textPrimary,
          fontSize: 15,
        ),
        bodyMedium: TextStyle(
          color: SakuraColors.textSecondary,
          fontSize: 13,
        ),
        labelSmall: TextStyle(
          color: SakuraColors.textHint,
          fontSize: 11,
          letterSpacing: 0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: SakuraColors.surface,
        selectedItemColor: SakuraColors.pink,
        unselectedItemColor: SakuraColors.textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      extensions: const [],
    );
  }
}