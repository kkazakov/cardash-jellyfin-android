import 'package:flutter/material.dart';

import 'accent_choice.dart';

/// Design tokens for CarDash Jellyfin.
///
/// The palette is deliberately warm-neutral with a configurable accent; the
/// same token set is used by the light and dark themes so the whole app can
/// cross-fade between them.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.canvasDeep,
    required this.surface,
    required this.surfaceStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.border,
    required this.danger,
    required this.warning,
    required this.shadow,
  });

  final Color canvas;
  final Color canvasDeep;
  final Color surface;
  final Color surfaceStrong;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;
  final Color border;
  final Color danger;
  final Color warning;
  final Color shadow;

  static const light = AppColors(
    canvas: Color(0xFFF2F1EC),
    canvasDeep: Color(0xFFE8E8E0),
    surface: Color(0xFFFBFBF8),
    surfaceStrong: Color(0xFFFFFFFF),
    ink: Color(0xFF131711),
    inkMuted: Color(0xFF646A60),
    inkFaint: Color(0xFF8B9188),
    accent: Color(0xFF3E7A32),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFDCEAD4),
    border: Color(0xFFDDDCD4),
    danger: Color(0xFFA74736),
    warning: Color(0xFFD89B00),
    shadow: Color(0xFF141A12),
  );

  static AppColors lightFor(AccentChoice accent) {
    return light.copyWith(
      accent: accent.lightAccent,
      accentInk: accent.lightInk,
      accentSoft: accent.lightSoft,
    );
  }

  static AppColors darkFor(AccentChoice accent) {
    final tint = accent.darkAccent;
    return dark.copyWith(
      // Keep the dark surfaces neutral and tint them toward the chosen accent.
      // Without this the fixed green base shows through even when Blue is picked.
      canvas: Color.alphaBlend(
        tint.withValues(alpha: 0.11),
        const Color(0xFF090B0D),
      ),
      canvasDeep: Color.alphaBlend(
        tint.withValues(alpha: 0.07),
        const Color(0xFF06080A),
      ),
      surface: Color.alphaBlend(
        tint.withValues(alpha: 0.045),
        const Color(0xFF14171A),
      ),
      surfaceStrong: Color.alphaBlend(
        tint.withValues(alpha: 0.035),
        const Color(0xFF1A1E21),
      ),
      border: Color.alphaBlend(
        tint.withValues(alpha: 0.10),
        const Color(0xFF293033),
      ),
      accent: accent.darkAccent,
      accentInk: accent.darkInk,
      accentSoft: accent.darkSoft,
    );
  }

  static const dark = AppColors(
    canvas: Color(0xFF0B0F0C),
    canvasDeep: Color(0xFF070A08),
    surface: Color(0xFF151A15),
    surfaceStrong: Color(0xFF1B211A),
    ink: Color(0xFFF1F3EC),
    inkMuted: Color(0xFF9AA294),
    inkFaint: Color(0xFF6F776C),
    accent: Color(0xFF8BCB77),
    accentInk: Color(0xFF0A1208),
    accentSoft: Color(0xFF22321B),
    border: Color(0xFF293026),
    danger: Color(0xFFE08A76),
    warning: Color(0xFFFFC928),
    shadow: Color(0xFF000000),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? canvasDeep,
    Color? surface,
    Color? surfaceStrong,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? accent,
    Color? accentInk,
    Color? accentSoft,
    Color? border,
    Color? danger,
    Color? warning,
    Color? shadow,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      canvasDeep: canvasDeep ?? this.canvasDeep,
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentSoft: accentSoft ?? this.accentSoft,
      border: border ?? this.border,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasDeep: Color.lerp(canvasDeep, other.canvasDeep, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceStrong: Color.lerp(surfaceStrong, other.surfaceStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      border: Color.lerp(border, other.border, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// A light accent wash used behind the home screen.
BoxDecoration homeBackground(AppColors colors, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [colors.canvas, colors.canvasDeep, colors.canvas]
          : [colors.canvas, const Color(0xFFF7F5EF), colors.canvasDeep],
      stops: const [0.0, 0.55, 1.0],
    ),
  );
}
