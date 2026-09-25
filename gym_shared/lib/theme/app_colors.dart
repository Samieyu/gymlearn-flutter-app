import 'package:flutter/material.dart';

class AppColors {
  // Primary brand palette
  static const Color background = Color(0xFF0F172A); // Deep navy/charcoal
  static const Color surface = Color(0xFF1E293B);    // Slate navy card surface
  static const Color surfaceElevated = Color(0xFF243247); // Elevated surface
  static const Color border = Color(0xFF334155);     // Card & outline border

  // Accent & action
  static const Color neonLime = Color(0xFFCCFF00);   // Vibrant neon lime-green accent
  static const Color neonLimeHover = Color(0xFFB5E600);
  static const Color onNeonLime = Color(0xFF0F172A); // Deep dark text/icon on lime

  // Text colors
  static const Color textPrimary = Color(0xFFF8FAFC);   // High-contrast clean white
  static const Color textSecondary = Color(0xFF94A3B8); // Muted slate text
  static const Color textMuted = Color(0xFF64748B);

  // Difficulty Badges
  static const Color difficultyBeginner = Color(0xFF22C55E);     // Emerald green
  static const Color difficultyIntermediate = Color(0xFFF59E0B); // Amber
  static const Color difficultyAdvanced = Color(0xFFEF4444);     // Coral red

  // Status & Safety
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color success = Color(0xFF4ADE80);
}
