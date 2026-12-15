import 'package:flutter/material.dart';

import 'accent_choice.dart';
import 'app_colors.dart';
import 'layout_scale.dart';

/// Material 3 theme built from the CarDash Mica token set.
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

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.borderStrong, width: 1.25),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      fontFamily: 'Manrope',
      textTheme: textTheme,
      iconTheme: IconThemeData(color: colors.ink, size: 24),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accent,
        inactiveTrackColor: colors.borderStrong,
        thumbColor: colors.accent,
        overlayColor: colors.accent.withValues(alpha: 0.14),
        trackHeight: 8,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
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
          horizontal: 18,
          vertical: 14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.accent, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.ink,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: colors.canvas),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Color(0xCC04070B),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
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
        fontSize: size * LayoutScale.textScale,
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
        52,
        FontWeight.w800,
        800,
        height: 0.9,
        letterSpacing: -1.5,
      ),
      headlineLarge: style(
        42,
        FontWeight.w700,
        700,
        height: 1.04,
        letterSpacing: -1.1,
      ),
      headlineMedium: style(
        38,
        FontWeight.w700,
        700,
        height: 1.08,
        letterSpacing: -0.9,
      ),
      headlineSmall: style(
        32,
        FontWeight.w700,
        700,
        height: 1.12,
        letterSpacing: -0.5,
      ),
      titleLarge: style(
        28,
        FontWeight.w700,
        700,
        height: 1.15,
        letterSpacing: -0.3,
      ),
      titleMedium: style(
        24,
        FontWeight.w700,
        700,
        height: 1.18,
        letterSpacing: -0.2,
      ),
      titleSmall: style(21, FontWeight.w700, 700, height: 1.2),
      bodyLarge: style(20, FontWeight.w500, 500, height: 1.3),
      bodyMedium: style(18, FontWeight.w500, 500, height: 1.3),
      bodySmall: style(16, FontWeight.w600, 600, height: 1.25),
      labelLarge: style(22, FontWeight.w700, 700, height: 1.15),
      labelMedium: style(18, FontWeight.w600, 600, height: 1.2),
      labelSmall: style(15, FontWeight.w600, 600, height: 1.2),
    ).apply(bodyColor: colors.ink, displayColor: colors.ink);
  }
}
