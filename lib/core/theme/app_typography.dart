import 'package:flutter/material.dart';

/// App typography definitions according to DESIGN.md Section 3
class AppTypography {
  const AppTypography._();

  static TextTheme createTextTheme(Color inkColor, Color inkMutedColor) {
    return TextTheme(
      // Display: 32, 600, 1.08
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.08,
        letterSpacing: -0.5,
        color: inkColor,
      ),
      // Headline: 24, 600, 1.15
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.25,
        color: inkColor,
      ),
      // Title: 18, 600, 1.25
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: inkColor,
      ),
      // Body: 15, 400/500, 1.45
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: inkColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: inkColor,
      ),
      bodySmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: inkMutedColor,
      ),
      // Label: 13, 500, 1.3
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.0,
        color: inkColor,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: inkColor,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: inkMutedColor,
      ),
    );
  }

  /// TextStyle helper for monetary figures using tabular figures
  static TextStyle tabularFigures(TextStyle baseStyle) {
    return baseStyle.copyWith(
      fontFeatures: const [
        FontFeature.tabularFigures(),
      ],
    );
  }
}

