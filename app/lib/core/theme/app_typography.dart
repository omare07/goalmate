/// GoalMate App Typography
///
/// Typography scale and text styles for the 2026 transformation.
/// Uses 'Outfit' for a modern, premium feel.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography scale for the app
class AppTypography {
  AppTypography._();

  // Base font family
  static String get fontFamily => GoogleFonts.outfit().fontFamily!;

  // --- 2026 Display Scale ---

  static TextStyle displayLarge = GoogleFonts.outfit(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.96, // -2%
    height: 1.1,
    color: AppColors.textPrimary,
  );

  static TextStyle displayMedium = GoogleFonts.outfit(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.72,
    height: 1.1,
    color: AppColors.textPrimary,
  );

  static TextStyle displaySmall = GoogleFonts.outfit(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.56,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  // --- 2026 Headline Scale ---

  static TextStyle headlineLarge = GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.48, // -1%
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static TextStyle headlineMedium = GoogleFonts.outfit(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static TextStyle headlineSmall = GoogleFonts.outfit(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.18,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  // --- 2026 Body Scale ---

  static TextStyle bodyLarge = GoogleFonts.outfit(
    fontSize: 17,
    fontWeight: FontWeight.normal,
    letterSpacing: -0.17,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static TextStyle bodyMedium = GoogleFonts.outfit(
    fontSize: 15,
    fontWeight: FontWeight.normal,
    letterSpacing: 0,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static TextStyle bodySmall = GoogleFonts.outfit(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.textTertiary,
  );

  // --- 2026 Label & Action Scale ---

  static TextStyle labelLarge = GoogleFonts.outfit(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.6, // +5%
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static TextStyle labelMedium = GoogleFonts.outfit(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.2,
    color: AppColors.textSecondary,
  );

  // Button text style
  static TextStyle button = GoogleFonts.outfit(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.2,
    color: AppColors.onPrimary,
  );
}

/// Get TextTheme for Material app
TextTheme getTextTheme() {
  return TextTheme(
    displayLarge: AppTypography.displayLarge,
    displayMedium: AppTypography.displayMedium,
    displaySmall: AppTypography.displaySmall,
    headlineLarge: AppTypography.headlineLarge,
    headlineMedium: AppTypography.headlineMedium,
    headlineSmall: AppTypography.headlineSmall,
    bodyLarge: AppTypography.bodyLarge,
    bodyMedium: AppTypography.bodyMedium,
    bodySmall: AppTypography.bodySmall,
    labelLarge: AppTypography.labelLarge,
    labelMedium: AppTypography.labelMedium,
  );
}

