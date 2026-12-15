import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'app_icon.dart';
import 'brand_dots.dart';
import 'pressable.dart';

/// Fixed left navigation rail on every subpage with large Back and Home tiles.
class NavigationSpine extends StatelessWidget {
  const NavigationSpine({
    super.key,
    required this.onBack,
    required this.onHome,
    this.backLabel = 'Back',
  });

  final VoidCallback onBack;
  final VoidCallback onHome;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final tileHeight = l.dp(116);
    return SizedBox(
      width: l.spineWidth,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(l.dp(30)),
          border: Border.all(color: colors.border, width: l.dp(2)),
        ),
        padding: EdgeInsets.all(l.dp(8)),
        child: Column(
          children: [
            _SpineTile(
              iconAsset: 'assets/icons/arrow-left.svg',
              label: backLabel,
              height: tileHeight,
              onTap: onBack,
              semanticLabel: backLabel,
            ),
            const Spacer(),
            BrandDots(size: l.dp(8), gap: l.dp(5)),
            const Spacer(),
            _SpineTile(
              iconAsset: 'assets/icons/home.svg',
              label: 'Home',
              height: tileHeight,
              onTap: onHome,
              semanticLabel: 'Home',
            ),
          ],
        ),
      ),
    );
  }
}

class _SpineTile extends StatelessWidget {
  const _SpineTile({
    required this.iconAsset,
    required this.label,
    required this.height,
    required this.onTap,
    required this.semanticLabel,
  });

  final String iconAsset;
  final String label;
  final double height;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = colors.surfaceStrong;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Pressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        pressedScale: 0.96,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: isDark ? 0.06 : 0.0),
                  fill,
                ),
                fill,
              ],
            ),
            borderRadius: BorderRadius.circular(l.dp(22)),
            border: Border.all(color: colors.borderBright, width: l.dp(2.5)),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: isDark ? 0.32 : 0.09),
                blurRadius: l.dp(12),
                offset: Offset(0, l.dp(4)),
              ),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: l.dp(6),
                vertical: l.dp(8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(iconAsset, size: l.dp(38), color: colors.ink),
                  SizedBox(height: l.dp(8)),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(20),
                      fontWeight: FontWeight.w800,
                      fontVariations: const [FontVariation('wght', 800)],
                      height: 1.1,
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
