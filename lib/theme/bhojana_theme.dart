import 'package:flutter/material.dart';

// ==========================================
// BHOJANA DESIGN SYSTEM & THEME TOKENS
// ==========================================
class BhojanaColors {
  static const Color terracotta = Color(0xFFD45B34); // Primary Brand, Action Buttons, Key Badges
  static const Color elayilaGreen = Color(0xFF2A5C3B); // Secondary/Success, Trust Badges, Active Status
  static const Color cream = Color(0xFFFAF6F0); // Scaffold Background, Card Base Surfaces
  static const Color charcoal = Color(0xFF1E221E); // Primary Typography, High-Contrast Outlines
  static const Color sand = Color(0xFFE8DFD1); // Dividers, Disabled Form States, Subtle Borders
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color darkSidebar = Color(0xFF141814); // Deep Forest Charcoal for sleek sidebar
}

class BhojanaTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Segoe UI',
      scaffoldBackgroundColor: BhojanaColors.cream,
      primaryColor: BhojanaColors.terracotta,
      colorScheme: const ColorScheme.light(
        primary: BhojanaColors.terracotta,
        secondary: BhojanaColors.elayilaGreen,
        surface: BhojanaColors.cardWhite,
        onPrimary: Colors.white,
        onSurface: BhojanaColors.charcoal,
      ),
      cardTheme: CardThemeData(
        color: BhojanaColors.cardWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: BhojanaColors.sand, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BhojanaColors.terracotta,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BhojanaColors.terracotta,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
