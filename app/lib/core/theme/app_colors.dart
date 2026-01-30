/// GoalMate App Colors
///
/// High-fidelity, HSL-based color palette for the 2026 transformation.
/// Focuses on depth, translucency, and digital serenity.
import 'package:flutter/material.dart';

/// App color palette based on 2026 design standards
class AppColors {
  AppColors._();

  // --- Monochromatic Foundations ---
  
  // Light Mode (Pearl)
  static const Color pearlWhite = Color(0xFFF8F9FA);
  static const Color pearlGray = Color(0xFFE9ECEF);
  
  // Dark Mode (Obsidian)
  static const Color obsidianBlack = Color(0xFF0A0A0B);
  static const Color obsidianGray = Color(0xFF161618);
  
  // --- Accent Colors (Single-Point Focus) ---
  
  // Electric Blue (Primary)
  static const Color electricBlue = Color(0xFF007AFF);
  static const Color electricBlueLight = Color(0xFF47A1FF);
  static const Color electricBlueDark = Color(0xFF0056B3);
  
  // Emerald (Success)
  static const Color emerald = Color(0xFF34C759);
  
  // Sunset Orange (Warning/Accent)
  static const Color sunsetOrange = Color(0xFFFF9500);
  
  // Deep Crimson (Error)
  static const Color deepCrimson = Color(0xFFFF3B30);

  // --- Glassmorphism 2.0 Tokens ---
  
  // Light Mode Glass
  static Color glassWhite(double opacity) => Colors.white.withOpacity(opacity);
  static Color glassBorderLight = Colors.black.withOpacity(0.05);
  
  // Dark Mode Glass
  static Color glassBlack(double opacity) => Colors.black.withOpacity(opacity);
  static Color glassBorderDark = Colors.white.withOpacity(0.1);

  // --- Semantic Mapping (Adaptive) ---
  
  // Backgrounds
  static const Color background = pearlWhite;
  static const Color backgroundDark = obsidianBlack;
  
  static const Color surface = Colors.white;
  static const Color surfaceDark = obsidianGray;
  
  // Text
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary = Color(0xFFC7C7CC);
  
  static const Color textPrimaryDark = Color(0xFFF2F2F7);
  static const Color textSecondaryDark = Color(0xFF98989D);
  static const Color textTertiaryDark = Color(0xFF48484A);

  // UI Elements
  static const Color border = Color(0xFFD1D1D6);
  static const Color borderDark = Color(0xFF38383A);
  
  static const Color divider = Color(0xFFE5E5EA);
  static const Color dividerDark = Color(0xFF2C2C2E);

  // Legacy mappings for compatibility (will be phased out)
  static const Color primary = electricBlue;
  static const Color primaryLight = electricBlueLight;
  static const Color primaryDark = electricBlueDark;
  static const Color primaryContainer = Color(0xFFE5F1FF);
  static const Color onPrimary = Colors.white;
  static const Color onPrimaryContainer = electricBlueDark;
  
  static const Color secondary = emerald;
  static const Color secondaryContainer = Color(0xFFE8F9EE);
  static const Color onSecondary = Colors.white;
  static const Color onSecondaryContainer = Color(0xFF0D501F);
  
  static const Color accent = sunsetOrange;
  static const Color error = deepCrimson;
  static const Color errorContainer = Color(0xFFFFEBEA);
}

