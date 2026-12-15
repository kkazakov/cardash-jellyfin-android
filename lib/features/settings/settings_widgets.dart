import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/pressable.dart';

/// Icon chip used inside settings rows and cards.
class SettingsIconChip extends StatelessWidget {
  const SettingsIconChip({
    super.key,
    required this.iconAsset,
    this.size,
    this.iconSize,
    this.accent = true,
  });

  final String iconAsset;
  final double? size;
  final double? iconSize;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final chip = size ?? l.dp(56);
    final icon = iconSize ?? l.dp(30);
    return Container(
      width: chip,
      height: chip,
      decoration: BoxDecoration(
        color: accent ? colors.accentSoft : colors.surfaceLayer,
        borderRadius: BorderRadius.circular(chip * 0.28),
        border: Border.all(
          color: accent ? colors.accent.withValues(alpha: 0.35) : colors.border,
          width: l.dp(1.5),
        ),
      ),
      alignment: Alignment.center,
      child: AppIcon(
        iconAsset,
        size: icon,
        color: accent ? colors.accent : colors.ink,
      ),
    );
  }
}

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Divider(height: l.dp(2), thickness: l.dp(2), color: colors.border);
  }
}

class SettingsDividerSpacer extends StatelessWidget {
  const SettingsDividerSpacer({super.key});

  @override
  Widget build(BuildContext context) => const SettingsDivider();
}

/// Standard large settings row with leading icon, title, short helper line and
/// trailing control. Minimum height is 96 dp at 1280×800.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.iconAsset,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? iconAsset;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: l.dp(96)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: l.dp(14)),
        child: Row(
          children: [
            if (iconAsset != null) ...[
              SettingsIconChip(iconAsset: iconAsset!, accent: false),
              SizedBox(width: l.dp(16)),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(29),
                      fontWeight: FontWeight.w800,
                      fontVariations: const [FontVariation('wght', 800)],
                      height: 1.12,
                      color: colors.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: l.dp(3)),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(21),
                        fontWeight: FontWeight.w600,
                        fontVariations: const [FontVariation('wght', 600)],
                        height: 1.2,
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[SizedBox(width: l.dp(14)), trailing!],
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return Pressable(onTap: onTap, child: content);
  }
}

/// Giant tappable category tile on the Settings Hub.
class SettingsHubTile extends StatelessWidget {
  const SettingsHubTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.onTap,
    this.dotColor,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final VoidCallback onTap;
  final Color? dotColor;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return CockpitPanel(
      onTap: onTap,
      semanticLabel: '$title. $subtitle',
      padding: EdgeInsets.all(l.dp(24)),
      radius: 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: l.dp(92),
                height: l.dp(92),
                decoration: BoxDecoration(
                  color: colors.surfaceLayer,
                  borderRadius: BorderRadius.circular(l.dp(26)),
                  border: Border.all(color: colors.border),
                ),
                alignment: Alignment.center,
                child: AppIcon(iconAsset, size: l.dp(48), color: colors.accent),
              ),
              const Spacer(),
              Container(
                width: l.dp(58),
                height: l.dp(58),
                decoration: BoxDecoration(
                  color: colors.surfaceStrong,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.borderStrong,
                    width: l.dp(2),
                  ),
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  'assets/icons/chevron-right.svg',
                  size: l.dp(26),
                  color: colors.inkMuted,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(36),
              fontWeight: FontWeight.w800,
              fontVariations: const [FontVariation('wght', 800)],
              height: 1.08,
              letterSpacing: l.sp(-0.6),
              color: colors.ink,
            ),
          ),
          SizedBox(height: l.dp(6)),
          Row(
            children: [
              if (dotColor != null) ...[
                Container(
                  width: l.dp(12),
                  height: l.dp(12),
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: l.dp(9)),
              ],
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(22),
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    height: 1.2,
                    color: colors.inkMuted,
                  ),
                ),
              ),
              if (badge != null) ...[
                SizedBox(width: l.dp(10)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: l.dp(12),
                    vertical: l.dp(4),
                  ),
                  decoration: BoxDecoration(
                    color: colors.warning.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.warning, width: l.dp(1.5)),
                  ),
                  child: Text(
                    badge!,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(17),
                      fontWeight: FontWeight.w800,
                      fontVariations: const [FontVariation('wght', 800)],
                      height: 1.1,
                      color: colors.warning,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared large title/helper text style used inside settings panels.
TextStyle settingsTitleStyle(BuildContext context, double size) {
  final l = context.layout;
  return TextStyle(
    fontFamily: 'Manrope',
    fontSize: l.sp(size),
    fontWeight: FontWeight.w800,
    fontVariations: const [FontVariation('wght', 800)],
    height: 1.1,
    color: context.colors.ink,
  );
}

TextStyle settingsMutedStyle(
  BuildContext context,
  double size, {
  Color? color,
}) {
  final l = context.layout;
  return TextStyle(
    fontFamily: 'Manrope',
    fontSize: l.sp(size),
    fontWeight: FontWeight.w600,
    fontVariations: const [FontVariation('wght', 600)],
    height: 1.25,
    color: color ?? context.colors.inkMuted,
  );
}
