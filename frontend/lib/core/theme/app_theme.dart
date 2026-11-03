import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF382A54);
  static const plum = Color(0xFF7353A6);
  static const lavender = Color(0xFFB7A2DD);
  static const pink = Color(0xFFF2A2B8);
  static const butter = Color(0xFFFFE4A6);
  static const cream = Color(0xFFFFF9F1);
  static const muted = Color(0xFF776D83);
  static const error = Color(0xFF9D354B);
}

ThemeData buildAppTheme({Brightness brightness = Brightness.light}) =>
    ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brightness == Brightness.dark
            ? const Color(0xFF7A1422)
            : AppColors.plum,
        brightness: brightness,
        surface: brightness == Brightness.dark
            ? const Color(0xFF4A0D14)
            : AppColors.cream,
      ),
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF4A0D14)
          : AppColors.cream,
      fontFamily: 'Nunito',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
        bodyMedium: TextStyle(color: AppColors.muted),
      ),
    );
