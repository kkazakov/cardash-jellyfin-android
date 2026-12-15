import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'app_icon.dart';
import 'pressable.dart';

enum CockpitButtonVariant { primary, raised, danger, ghost }

/// Large rounded button used for every action that matters while driving.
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
    this.radius = 14,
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
    final active = enabled && onTap != null;
    final Color fill;
    final Color fg;
    final Color stroke;
    switch (variant) {
      case CockpitButtonVariant.primary:
        fill = colors.accent;
        fg = colors.accentInk;
        stroke = colors.accent;
      case CockpitButtonVariant.raised:
        fill = colors.surfaceStrong;
        fg = colors.ink;
        stroke = colors.borderStrong;
      case CockpitButtonVariant.danger:
        fill = colors.dangerSoft;
        fg = colors.danger;
        stroke = colors.danger.withValues(alpha: 0.38);
      case CockpitButtonVariant.ghost:
        fill = Colors.transparent;
        fg = colors.ink;
        stroke = colors.borderStrong;
    }
    final h = height ?? l.dp(66);
    final iconSz = iconSize ?? l.sp(24);
    final textSz = fontSize ?? l.sp(22);
    final r = l.dp(radius);

    final BoxDecoration decoration;
    switch (variant) {
      case CockpitButtonVariant.primary:
        decoration = BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                Colors.white.withValues(alpha: colors.isDark ? 0.12 : 0.10),
                colors.accent,
              ),
              colors.accent,
            ],
          ),
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: stroke, width: l.dp(1.25)),
          boxShadow: [
            BoxShadow(
              color: colors.accent.withValues(
                alpha: colors.isDark ? 0.18 : 0.16,
              ),
              blurRadius: l.dp(14),
              spreadRadius: -3,
              offset: Offset(0, l.dp(4)),
            ),
          ],
        );
      case CockpitButtonVariant.raised:
        decoration = colors.raisedSurface(radius: r, borderWidth: l.dp(1.25));
      case CockpitButtonVariant.danger:
        decoration = BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: stroke, width: l.dp(1.25)),
        );
      case CockpitButtonVariant.ghost:
        decoration = BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: stroke, width: l.dp(1.25)),
        );
    }

    final content = Opacity(
      opacity: active ? 1 : 0.42,
      child: Container(
        height: h,
        constraints: minWidth == null
            ? null
            : BoxConstraints(minWidth: l.dp(minWidth!)),
        padding: padding ?? EdgeInsets.symmetric(horizontal: l.dp(22)),
        alignment: Alignment.center,
        decoration: decoration,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconAsset != null) ...[
              AppIcon(iconAsset!, size: iconSz, color: fg),
              SizedBox(width: l.dp(10)),
            ] else if (icon != null) ...[
              Icon(icon, size: iconSz, color: fg),
              SizedBox(width: l.dp(10)),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: textSz,
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  height: 1.1,
                  letterSpacing: -0.1,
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
            borderRadius: BorderRadius.circular(r),
            child: content,
          )
        : content;
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
