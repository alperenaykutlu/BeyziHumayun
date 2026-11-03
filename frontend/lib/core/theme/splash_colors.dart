import 'package:flutter/material.dart';

abstract final class SplashColors {
  static const bgDeep = Color(0xFF4A0D14);
  static const burgundy = Color(0xFF7A1422);
  static const gold = Color(0xFFE0A526);
  static const goldLight = Color(0xFFFFD45E);
  static const goldDark = Color(0xFFA8691A);
  static const crimson = Color(0xFFA8202D);
  static const domeBlue = Color(0xFF1F5FA6);
  static const diamondCyan = Color(0xFF5CC8F0);
  static const parchment = Color(0xFFF3E3BD);
  static const outlineBrown = Color(0xFF3B1A0E);
  static const eggCream = Color(0xFFF6E7C8);
  static const textMuted = Color(0xFFC9A98A);
  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [burgundy, bgDeep],
  );
}
