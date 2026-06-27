import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Brand Colors
  static const Color primary = Color(0xFF16A34A);
  static const Color primaryContainer = Color(0xFFE8F5E9);
  static const Color onPrimary = Colors.white;
  static const Color onPrimaryContainer = Color(0xFF003300);

  static const Color secondary = Color(0xFF2563EB);
  static const Color secondaryContainer = Color(0xFFEFF6FF);
  static const Color onSecondary = Colors.white;
  static const Color onSecondaryContainer = Color(0xFF1E3A8A);

  static const Color tertiary = Color(0xFF825100);
  static const Color tertiaryContainer = Color(0xFFFFDDB8);
  static const Color onTertiary = Colors.white;
  static const Color onTertiaryContainer = Color(0xFF2A1700);

  // Background & Surfaces
  static const Color background = Color(0xFFF8F9FF);
  static const Color onBackground = Color(0xFF0B1C30);
  static const Color surface = Color(0xFFF8F9FF);
  static const Color onSurface = Color(0xFF0B1C30);
  static const Color onSurfaceVariant = Color(0xFF3E4A3D);

  static const Color surfaceContainerLowest = Colors.white;
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFDCE9FF);
  static const Color surfaceContainerHighest = Color(0xFFD3E4FE);

  // Outlines & Borders
  static const Color outline = Color(0xFF6E7B6C);
  static const Color outlineVariant = Color(0xFFBDCABA);

  // Semantic Colors
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Colors.white;
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color success = Color(0xFF16A34A);
  static const Color info = Color(0xFF2563EB);
  static const Color warning = Color(0xFFD97706);

  // Modern Gradients
  static const List<Color> primaryGradient = [Color(0xFF16A34A), Color(0xFF10B981)];
  static const List<Color> secondaryGradient = [Color(0xFF2563EB), Color(0xFF3B82F6)];
  static const List<Color> goldGradient = [Color(0xFFF59E0B), Color(0xFFD97706)];
  static const List<Color> surfaceGradient = [Colors.white, Color(0xFFF0F4FF)];
}
