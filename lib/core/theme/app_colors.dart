import 'package:flutter/material.dart';

/// Color tokens distilled from the 021 Trade demo video. Centralised so widgets
/// never hard-code Colors directly — keeps the look consistent and themeable.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF2F2F2);

  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF8A8A8A);
  static const Color textTertiary = Color(0xFFB0B0B0);

  static const Color divider = Color(0xFFE6E6E6);
  static const Color iconDark = Color(0xFF1F1F1F);

  static const Color positive = Color(0xFF1FA950);
  static const Color negative = Color(0xFFE5413B);

  static const Color buttonPrimary = Color(0xFF111111);
  static const Color buttonSecondaryBorder = Color(0xFFCFCFCF);

  static const Color tabIndicator = Color(0xFF000000);
}
