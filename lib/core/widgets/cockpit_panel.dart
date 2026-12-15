import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'pressable.dart';

/// The core surface of the Mica system: passive panels stay flat with a
/// hairline edge; raised interactive surfaces get the mica sheen, a short
/// shadow and an optional accent halo when selected.
class CockpitPanel extends StatelessWidget {
  const CockpitPanel({
    super.key,
    required this.child,
    this.padding,
    this.radius = 20,
    this.color,
    this.borderColor,
    this.borderWidth = 1.25,
    this.raised = false,
    this.showShadow = true,
    this.glowColor,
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
  final Color? glowColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final r = l.dp(radius);
    final strokeWidth = l.dp(borderWidth);
    final decoration = raised
        ? colors.raisedSurface(
            radius: r,
            borderWidth: strokeWidth,
            fill: color,
            stroke: borderColor,
            shadowed: showShadow,
            glow: glowColor,
          )
        : colors.flatSurface(
            radius: r,
            borderWidth: strokeWidth,
            fill: color,
            stroke: borderColor,
          );
    final content = Container(
      padding: padding ?? EdgeInsets.all(l.dp(20)),
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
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
