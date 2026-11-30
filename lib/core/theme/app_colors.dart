import 'package:flutter/material.dart';

/// Brand palette. Theme-level colours are derived in [AppTheme].
abstract final class AppColors {
  static const Color primary = Color(0xFF0E7C66);
  static const Color primaryDark = Color(0xFF0A5C4C);
  static const Color primaryLight = Color(0xFFD6F2E8);
  static const Color primaryContainerDark = Color(0xFF1B3D35);

  static const Color accent = Color(0xFFF2A33A);
  static const Color accentLight = Color(0xFFFDEBD3);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Light surfaces & text
  static const Color scaffoldLight = Color(0xFFF6F6F2);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color outlineLight = Color(0xFFE5E7EB);
  static const Color textPrimaryLight = Color(0xFF171A19);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textDisabledLight = Color(0xFF9CA3AF);

  // Dark surfaces & text
  static const Color scaffoldDark = Color(0xFF0F1513);
  static const Color surfaceDark = Color(0xFF182019);
  static const Color surfaceDarkHigh = Color(0xFF1F2922);
  static const Color outlineDark = Color(0xFF2A332E);
  static const Color textPrimaryDark = Color(0xFFECEFEC);
  static const Color textSecondaryDark = Color(0xFF9AA39E);
  static const Color textDisabledDark = Color(0xFF6B756F);

  // Product tag colours
  static const Color tagSale = Color(0xFFDC2626);
  static const Color tagNew = Color(0xFF2563EB);
  static const Color tagHot = Color(0xFFEA580C);
  static const Color tagBestSeller = Color(0xFFB45309);

  static const Color star = Color(0xFFF5B301);
  static const Color scrim = Color(0xFF0B0F0E);
}
