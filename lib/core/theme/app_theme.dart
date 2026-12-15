import 'package:flutter/material.dart';

import 'accent_choice.dart';
import 'app_colors.dart';

/// Material 3 theme built from the CarDash Horizon token set.
class AppTheme {
  const AppTheme._();

  static ThemeData light({AccentChoice accent = AccentChoice.green}) =>
      _build(AppColors.lightFor(accent), Brightness.light);

  static ThemeData dark({AccentChoice accent = AccentChoice.green}) =>
      _build(AppColors.darkFor(accent), Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.accent,
          onPrimary: colors.accentInk,
          primaryContainer: colors.accentSoft,
          onPrimaryContainer: colors.ink,
          secondary: colors.accent,
          onSecondary: colors.accentInk,
          secondaryContainer: colors.accentSoft,
          onSecondaryContainer: colors.ink,
          surface: colors.surface,
          onSurface: colors.ink,
          surfaceContainerHighest: colors.surfaceStrong,
          outline: colors.borderStrong,
          outlineVariant: colors.border,
          error: colors.danger,
          onError: Colors.white,
        );

    final textTheme = _textTheme(colors);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      fontFamily: 'Manrope',
      textTheme: textTheme,
      iconTheme: IconThemeData(color: colors.ink, size: 28),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 2),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accent,
        inactiveTrackColor: colors.border,
        thumbColor: colors.accent,
        overlayColor: colors.accent.withValues(alpha: 0.16),
        trackHeight: 13,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 16),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 30),
        trackShape: const RoundedRectSliderTrackShape(),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        disabledActiveTrackColor: colors.border,
        disabledInactiveTrackColor: colors.border,
        disabledThumbColor: colors.inkDim,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceStrong,
        hintStyle: textTheme.bodyLarge?.copyWith(color: colors.inkDim),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colors.borderStrong, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colors.borderStrong, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colors.accent, width: 2.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.ink,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: colors.canvas),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Color(0xB3000000),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: [colors],
    );
  }

  static TextTheme _textTheme(AppColors colors) {
    TextStyle style(
      double size,
      FontWeight weight,
      int variation, {
      double? height,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontFamily: 'Manrope',
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: colors.ink,
        fontVariations: [FontVariation('wght', variation.toDouble())],
      );
    }

    return TextTheme(
      displayLarge: style(
        84,
        FontWeight.w800,
        800,
        height: 0.88,
        letterSpacing: -3.2,
      ),
      displayMedium: style(
        100,
        FontWeight.w800,
        800,
        height: 0.84,
        letterSpacing: -4.0,
      ),
      displaySmall: style(
        54,
        FontWeight.w800,
        800,
        height: 0.9,
        letterSpacing: -1.5,
      ),
      headlineLarge: style(
        46,
        FontWeight.w800,
        800,
        height: 1.04,
        letterSpacing: -1.2,
      ),
      headlineMedium: style(
        42,
        FontWeight.w800,
        800,
        height: 1.08,
        letterSpacing: -1.0,
      ),
      headlineSmall: style(
        36,
        FontWeight.w800,
        800,
        height: 1.12,
        letterSpacing: -0.6,
      ),
      titleLarge: style(
        32,
        FontWeight.w800,
        800,
        height: 1.15,
        letterSpacing: -0.4,
      ),
      titleMedium: style(
        28,
        FontWeight.w800,
        800,
        height: 1.18,
        letterSpacing: -0.2,
      ),
      titleSmall: style(24, FontWeight.w800, 800, height: 1.2),
      bodyLarge: style(22, FontWeight.w600, 600, height: 1.26),
      bodyMedium: style(20, FontWeight.w600, 600, height: 1.28),
      bodySmall: style(18, FontWeight.w700, 700, height: 1.24),
      labelLarge: style(24, FontWeight.w800, 800, height: 1.15),
      labelMedium: style(20, FontWeight.w700, 700, height: 1.2),
      labelSmall: style(16, FontWeight.w700, 700, height: 1.2),
    ).apply(bodyColor: colors.ink, displayColor: colors.ink);
  }
}
