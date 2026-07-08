import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Restrained type system: a single family, two weights doing almost all
/// the work (regular for body/labels, semi-bold/bold for headings and
/// emphasis). No decorative fonts. Using the platform default (Roboto/SF)
/// via Flutter's default TextTheme rather than pulling in a custom font —
/// keeps this looking native and official rather than "branded."
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Roboto';

  // ---- Headings ------------------------------------------------------------
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
    letterSpacing: -0.2,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  // ---- Body ------------------------------------------------------------------
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
    height: 1.4,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
    height: 1.4,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoalMuted,
    height: 1.4,
  );

  // ---- Labels / buttons / badges -----------------------------------------------
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoalMuted,
    letterSpacing: 0.4,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
  );

  // ---- Numeric / data displays (e.g. duty timer, coordinates) ----------------------
  static const TextStyle numeric = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}