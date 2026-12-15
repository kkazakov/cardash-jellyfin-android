import 'package:flutter/material.dart';

import 'accent_choice.dart';

/// CarDash Mica design tokens: Basalt dark and Mist light.
///
/// The palette is deliberately cool and low-chroma so live readings, active
/// controls and app shortcuts carry the color instead of the chrome.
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
    canvas: Color(0xFF06090F),
    canvasDeep: Color(0xFF03060A),
    surface: Color(0xFF0E141D),
    surfaceStrong: Color(0xFF141C28),
    surfaceLayer: Color(0xFF1B2534),
    border: Color(0xFF192331),
    borderStrong: Color(0xFF273548),
    borderBright: Color(0xFF4A617C),
    ink: Color(0xFFF4F8FC),
    inkMuted: Color(0xFFA8B7C9),
    inkDim: Color(0xFF7C8FA6),
    accent: Color(0xFF64EBC0),
    accentInk: Color(0xFF032019),
    accentSoft: Color(0xFF0E3A2F),
    danger: Color(0xFFFF7A6E),
    dangerSoft: Color(0x26FF7A6E),
    warning: Color(0xFFFFD166),
    shadow: Color(0xFF000000),
  );

  static const light = AppColors(
    canvas: Color(0xFFE9EEF5),
    canvasDeep: Color(0xFFDDE5EF),
    surface: Color(0xFFF4F7FB),
    surfaceStrong: Color(0xFFFFFFFF),
    surfaceLayer: Color(0xFFE6EDF5),
    border: Color(0xFFD4DEEA),
    borderStrong: Color(0xFFB8C6D8),
    borderBright: Color(0xFF7388A2),
    ink: Color(0xFF0B1523),
    inkMuted: Color(0xFF41526A),
    inkDim: Color(0xFF63758D),
    accent: Color(0xFF0D7356),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFD7EFE7),
    danger: Color(0xFFB3261E),
    dangerSoft: Color(0x1FB3261E),
    warning: Color(0xFFB57700),
    shadow: Color(0xFF0F1B2D),
  );

  bool get isDark => canvas.computeLuminance() < 0.35;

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
      // A faint accent lift in the backdrop keeps each accent present without
      // staining readings, tiles or secondary copy.
      canvas: Color.alphaBlend(tint.withValues(alpha: 0.035), dark.canvas),
      canvasDeep: Color.alphaBlend(
        tint.withValues(alpha: 0.025),
        dark.canvasDeep,
      ),
      surface: Color.alphaBlend(tint.withValues(alpha: 0.02), dark.surface),
      surfaceStrong: Color.alphaBlend(
        tint.withValues(alpha: 0.018),
        dark.surfaceStrong,
      ),
      accent: accent.darkAccent,
      accentInk: accent.darkInk,
      accentSoft: accent.darkSoft,
    );
  }

  /// Passive instrument surface: one quiet fill and a hairline edge.
  BoxDecoration flatSurface({
    required double radius,
    double borderWidth = 1.25,
    Color? fill,
    Color? stroke,
  }) {
    return BoxDecoration(
      color: fill ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: stroke ?? border, width: borderWidth),
    );
  }

  /// Touch surface: a soft diagonal mica sheen, a crisp hairline and a short
  /// grounding shadow. [glow] adds a restrained halo for the selected state.
  BoxDecoration raisedSurface({
    required double radius,
    double borderWidth = 1.25,
    Color? fill,
    Color? stroke,
    bool shadowed = true,
    Color? glow,
  }) {
    final base = fill ?? surfaceStrong;
    final top = isDark
        ? Color.alphaBlend(Colors.white.withValues(alpha: 0.055), base)
        : Color.alphaBlend(Colors.white.withValues(alpha: 0.65), base);
    final bottom = isDark
        ? Color.alphaBlend(Colors.black.withValues(alpha: 0.16), base)
        : Color.alphaBlend(canvasDeep.withValues(alpha: 0.24), base);
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [top, base, bottom],
        stops: const [0, 0.52, 1],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: stroke ?? borderStrong, width: borderWidth),
      boxShadow: [
        if (shadowed)
          BoxShadow(
            color: shadow.withValues(alpha: isDark ? 0.34 : 0.065),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        if (glow != null)
          BoxShadow(
            color: glow.withValues(alpha: isDark ? 0.22 : 0.14),
            blurRadius: 18,
            spreadRadius: -3,
          ),
      ],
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

/// Full-bleed dashboard background used by every screen.
BoxDecoration homeBackground(AppColors colors, Brightness brightness) {
  final top = brightness == Brightness.dark
      ? Color.alphaBlend(colors.accent.withValues(alpha: 0.022), colors.canvas)
      : colors.canvas;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [0, 0.48, 1],
      colors: [top, colors.canvas, colors.canvasDeep],
    ),
  );
}
