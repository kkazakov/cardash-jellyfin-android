import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'pressable.dart';

/// The core panel surface: passive panels use `surface`, raised interactive
/// surfaces use `surfaceStrong` with a brighter stroke, subtle top rim and
/// shadow so touch targets separate clearly from backdrop.
class CockpitPanel extends StatelessWidget {
  const CockpitPanel({
    super.key,
    required this.child,
    this.padding,
    this.radius = 30,
    this.color,
    this.borderColor,
    this.borderWidth = 2,
    this.raised = false,
    this.showShadow = true,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.pressedScale = 0.985,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final bool raised;
  final bool showShadow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = color ?? (raised ? colors.surfaceStrong : colors.surface);
    final stroke =
        borderColor ?? (raised ? colors.borderStrong : colors.border);
    final strokeWidth = borderWidth * l.scale;
    final r = l.dp(radius);
    final boxShadow = raised && showShadow
        ? [
            BoxShadow(
              color: colors.shadow.withValues(alpha: isDark ? 0.32 : 0.09),
              blurRadius: l.dp(18),
              offset: Offset(0, l.dp(6)),
            ),
          ]
        : null;
    final decoration = BoxDecoration(
      color: raised ? null : fill,
      gradient: raised
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: isDark ? 0.055 : 0.0),
                  fill,
                ),
                fill,
              ],
            )
          : null,
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: stroke, width: strokeWidth),
      boxShadow: boxShadow,
    );
    final content = Container(
      padding: padding ?? EdgeInsets.all(l.dp(24)),
      decoration: decoration,
      child: child,
    );
    if (onTap == null && onLongPress == null) return content;
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      pressedScale: pressedScale,
      borderRadius: BorderRadius.circular(r),
      child: content,
    );
  }
}
