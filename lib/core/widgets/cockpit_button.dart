import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'app_icon.dart';
import 'pressable.dart';

enum CockpitButtonVariant { primary, raised, danger, ghost }

/// Large pill/rounded button used for every action that matters while driving.
class CockpitButton extends StatelessWidget {
  const CockpitButton({
    super.key,
    required this.label,
    this.onTap,
    this.iconAsset,
    this.icon,
    this.variant = CockpitButtonVariant.primary,
    this.height,
    this.minWidth,
    this.padding,
    this.fontSize,
    this.iconSize,
    this.expand = false,
    this.enabled = true,
    this.semanticLabel,
    this.radius = 24,
  });

  final String label;
  final VoidCallback? onTap;
  final String? iconAsset;
  final IconData? icon;
  final CockpitButtonVariant variant;
  final double? height;
  final double? minWidth;
  final EdgeInsetsGeometry? padding;
  final double? fontSize;
  final double? iconSize;
  final bool expand;
  final bool enabled;
  final String? semanticLabel;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = enabled && onTap != null;
    final Color fill;
    final Color fg;
    final Color stroke;
    final bool shadow;
    switch (variant) {
      case CockpitButtonVariant.primary:
        fill = colors.accent;
        fg = colors.accentInk;
        stroke = colors.accent;
        shadow = true;
      case CockpitButtonVariant.raised:
        fill = colors.surfaceStrong;
        fg = colors.ink;
        stroke = colors.borderBright;
        shadow = true;
      case CockpitButtonVariant.danger:
        fill = colors.dangerSoft;
        fg = colors.danger;
        stroke = colors.danger;
        shadow = false;
      case CockpitButtonVariant.ghost:
        fill = Colors.transparent;
        fg = colors.ink;
        stroke = colors.borderStrong;
        shadow = false;
    }
    final h = height ?? l.dp(78);
    final iconSz = iconSize ?? l.sp(28);
    final textSz = fontSize ?? l.sp(26);
    final decoration = BoxDecoration(
      color:
          (variant == CockpitButtonVariant.raised ||
              variant == CockpitButtonVariant.primary)
          ? null
          : fill,
      gradient:
          (variant == CockpitButtonVariant.raised ||
              variant == CockpitButtonVariant.primary)
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: isDark ? 0.07 : 0.12),
                  fill,
                ),
                fill,
              ],
            )
          : null,
      borderRadius: BorderRadius.circular(l.dp(radius)),
      border: Border.all(color: stroke, width: l.dp(2.5)),
      boxShadow: shadow
          ? [
              BoxShadow(
                color: colors.shadow.withValues(alpha: isDark ? 0.34 : 0.10),
                blurRadius: l.dp(16),
                offset: Offset(0, l.dp(5)),
              ),
            ]
          : null,
    );

    final content = Opacity(
      opacity: active ? 1 : 0.42,
      child: Container(
        height: h,
        constraints: minWidth == null
            ? null
            : BoxConstraints(minWidth: l.dp(minWidth!)),
        padding: padding ?? EdgeInsets.symmetric(horizontal: l.dp(26)),
        alignment: Alignment.center,
        decoration: decoration,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconAsset != null) ...[
              AppIcon(iconAsset!, size: iconSz, color: fg),
              SizedBox(width: l.dp(12)),
            ] else if (icon != null) ...[
              Icon(icon, size: iconSz, color: fg),
              SizedBox(width: l.dp(12)),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: textSz,
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  height: 1.1,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final button = active
        ? Pressable(
            onTap: onTap,
            semanticLabel: semanticLabel ?? label,
            pressedScale: 0.96,
            borderRadius: BorderRadius.circular(l.dp(radius)),
            child: content,
          )
        : content;
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
