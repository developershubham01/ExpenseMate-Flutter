import 'package:flutter/material.dart';

/// Semantic color tokens for ExpenseMate following DESIGN.md
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceRaised,
    required this.ink,
    required this.inkMuted,
    required this.border,
    required this.accent,
    required this.accentSoft,
    required this.positive,
    required this.positiveSoft,
    required this.negative,
    required this.negativeSoft,
    required this.supportYellow,
    required this.mutedMint,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceRaised;
  final Color ink;
  final Color inkMuted;
  final Color border;
  final Color accent;
  final Color accentSoft;
  final Color positive;
  final Color positiveSoft;
  final Color negative;
  final Color negativeSoft;
  final Color supportYellow;
  final Color mutedMint;

  static const light = AppColors(
    canvas: Color(0xFFF7F8FA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFDCECFC),
    ink: Color(0xFF222326),
    inkMuted: Color(0xFF646B75),
    border: Color(0xFFE6E9EE),
    accent: Color(0xFF7C3224),
    accentSoft: Color(0xFFF3E8E5),
    positive: Color(0xFF287A61),
    positiveSoft: Color(0xFFE5F3EE),
    negative: Color(0xFFB64B43),
    negativeSoft: Color(0xFFF9EAE8),
    supportYellow: Color(0xFFF7CF2D),
    mutedMint: Color(0xFF96C9BE),
  );

  static const dark = AppColors(
    canvas: Color(0xFF111316),
    surface: Color(0xFF1A1E23),
    surfaceRaised: Color(0xFF242B33),
    ink: Color(0xFFF3F5F7),
    inkMuted: Color(0xFFA6AFBA),
    border: Color(0xFF303842),
    accent: Color(0xFFD69A8D),
    accentSoft: Color(0xFF402D2B),
    positive: Color(0xFF77C8A8),
    positiveSoft: Color(0xFF203A32),
    negative: Color(0xFFF08D83),
    negativeSoft: Color(0xFF432927),
    supportYellow: Color(0xFFE8C94F),
    mutedMint: Color(0xFF79B9AC),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceRaised,
    Color? ink,
    Color? inkMuted,
    Color? border,
    Color? accent,
    Color? accentSoft,
    Color? positive,
    Color? positiveSoft,
    Color? negative,
    Color? negativeSoft,
    Color? supportYellow,
    Color? mutedMint,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      positive: positive ?? this.positive,
      positiveSoft: positiveSoft ?? this.positiveSoft,
      negative: negative ?? this.negative,
      negativeSoft: negativeSoft ?? this.negativeSoft,
      supportYellow: supportYellow ?? this.supportYellow,
      mutedMint: mutedMint ?? this.mutedMint,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveSoft: Color.lerp(positiveSoft, other.positiveSoft, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeSoft: Color.lerp(negativeSoft, other.negativeSoft, t)!,
      supportYellow: Color.lerp(supportYellow, other.supportYellow, t)!,
      mutedMint: Color.lerp(mutedMint, other.mutedMint, t)!,
    );
  }
}

/// Convenient extension on BuildContext to access AppColors
extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);
}

