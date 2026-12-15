import 'package:flutter/material.dart';

import 'accent_choice.dart';

/// CarDash Horizon design tokens: Deep Petrol dark and warm porcelain light.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.canvasDeep,
    required this.surface,
    required this.surfaceStrong,
    required this.surfaceLayer,
    required this.border,
    required this.borderStrong,
    required this.borderBright,
    required this.ink,
    required this.inkMuted,
    required this.inkDim,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.shadow,
  });

  final Color canvas;
  final Color canvasDeep;
  final Color surface;
  final Color surfaceStrong;
  final Color surfaceLayer;
  final Color border;
  final Color borderStrong;
  final Color borderBright;
  final Color ink;
  final Color inkMuted;
  final Color inkDim;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color shadow;

  static const dark = AppColors(
    canvas: Color(0xFF0A0E11),
    canvasDeep: Color(0xFF06090B),
    surface: Color(0xFF12191F),
    surfaceStrong: Color(0xFF18232B),
    surfaceLayer: Color(0xFF1F2C36),
    border: Color(0xFF24323C),
    borderStrong: Color(0xFF3F5563),
    borderBright: Color(0xFF557082),
    ink: Color(0xFFF4F8F7),
    inkMuted: Color(0xFFAEBDC6),
    inkDim: Color(0xFF728591),
    accent: Color(0xFF6BE8BE),
    accentInk: Color(0xFF042119),
    accentSoft: Color(0xFF103329),
    danger: Color(0xFFFF7E70),
    dangerSoft: Color(0x26FF7E70),
    warning: Color(0xFFFFD166),
    shadow: Color(0xFF000000),
  );

  static const light = AppColors(
    canvas: Color(0xFFEDECE5),
    canvasDeep: Color(0xFFE4E2D8),
    surface: Color(0xFFF8F7F1),
    surfaceStrong: Color(0xFFFFFFFF),
    surfaceLayer: Color(0xFFEFEEE7),
    border: Color(0xFFD3D1C5),
    borderStrong: Color(0xFFA3A79E),
    borderBright: Color(0xFF6D7975),
    ink: Color(0xFF0F1719),
    inkMuted: Color(0xFF435357),
    inkDim: Color(0xFF67777B),
    accent: Color(0xFF11795B),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFD6ECE5),
    danger: Color(0xFFB32B1D),
    dangerSoft: Color(0x1FB32B1D),
    warning: Color(0xFFC98A00),
    shadow: Color(0xFF0F1719),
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
      // Subtle accent tint keeps the chosen accent visible in the dark chrome.
      canvas: Color.alphaBlend(tint.withValues(alpha: 0.055), dark.canvas),
      canvasDeep: Color.alphaBlend(
        tint.withValues(alpha: 0.035),
        dark.canvasDeep,
      ),
      surface: Color.alphaBlend(tint.withValues(alpha: 0.035), dark.surface),
      surfaceStrong: Color.alphaBlend(
        tint.withValues(alpha: 0.03),
        dark.surfaceStrong,
      ),
      surfaceLayer: Color.alphaBlend(
        tint.withValues(alpha: 0.035),
        dark.surfaceLayer,
      ),
      border: Color.alphaBlend(tint.withValues(alpha: 0.08), dark.border),
      accent: accent.darkAccent,
      accentInk: accent.darkInk,
      accentSoft: accent.darkSoft,
    );
  }

  @override
  AppColors copyWith({
    Color? canvas,
    Color? canvasDeep,
    Color? surface,
    Color? surfaceStrong,
    Color? surfaceLayer,
    Color? border,
    Color? borderStrong,
    Color? borderBright,
    Color? ink,
    Color? inkMuted,
    Color? inkDim,
    Color? accent,
    Color? accentInk,
    Color? accentSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? shadow,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      canvasDeep: canvasDeep ?? this.canvasDeep,
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      surfaceLayer: surfaceLayer ?? this.surfaceLayer,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderBright: borderBright ?? this.borderBright,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkDim: inkDim ?? this.inkDim,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentSoft: accentSoft ?? this.accentSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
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
      surfaceLayer: Color.lerp(surfaceLayer, other.surfaceLayer, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderBright: Color.lerp(borderBright, other.borderBright, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkDim: Color.lerp(inkDim, other.inkDim, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Full-bleed background used by every screen.
BoxDecoration homeBackground(AppColors colors, Brightness brightness) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [colors.canvas, colors.canvasDeep],
    ),
  );
}
