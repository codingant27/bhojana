import 'package:flutter/material.dart';

// ==========================================
// BHOJANA DESIGN SYSTEM & THEME TOKENS
// ==========================================
class BhojanaColors {
  // AllTrails iOS Design System Palette
  static const Color terracotta = Color(0xFF2C5E3B); // AllTrails Signature Forest Pine Green
  static const Color elayilaGreen = Color(0xFF235330); // Deep Forest Green for Active Elements
  static const Color cream = Color(0xFFF7F9F7); // Clean AllTrails Off-White Canvas
  static const Color charcoal = Color(0xFF111827); // iOS High-Contrast Deep Charcoal Typography
  static const Color sand = Color(0xFFE5E7EB); // iOS Refined Hairline Border Slate
  static const Color cardWhite = Color(0xFFFFFFFF); // Crisp White Card Surface
  static const Color darkSidebar = Color(0xFF1B3B24); // AllTrails Deep Evergreen Sidebar/Header
  static const Color sage = Color(0xFFEBF4EC); // Soft Sage Background for Pills & Badges
  static const Color sageText = Color(0xFF1B4D29); // Dark Sage Text
  static const Color trailAmber = Color(0xFFD97706); // Warm Trail Gold for Ratings & Urgency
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
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: BhojanaColors.sand, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BhojanaColors.terracotta,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24), // AllTrails Stadium Pill CTA
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.2,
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
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
