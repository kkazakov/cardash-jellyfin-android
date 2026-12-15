import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/pressable.dart';

/// Icon plate used inside settings rows and cards.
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
    final chip = size ?? l.dp(48);
    final icon = iconSize ?? l.dp(25);
    return Container(
      width: chip,
      height: chip,
      decoration: BoxDecoration(
        color: accent ? colors.accentSoft : colors.surfaceLayer,
        borderRadius: BorderRadius.circular(chip * 0.24),
        border: Border.all(
          color: accent ? colors.accent.withValues(alpha: 0.18) : colors.border,
          width: l.dp(1.25),
        ),
      ),
      alignment: Alignment.center,
      child: AppIcon(
        iconAsset,
        size: icon,
        color: accent ? colors.accent : colors.inkMuted,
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
    return Divider(height: l.dp(1), thickness: l.dp(1), color: colors.border);
  }
}

class SettingsDividerSpacer extends StatelessWidget {
  const SettingsDividerSpacer({super.key});

  @override
  Widget build(BuildContext context) => const SettingsDivider();
}

/// Standard settings row with leading icon, title, short helper line and
/// trailing control.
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
      constraints: BoxConstraints(minHeight: l.dp(84)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: l.dp(11)),
        child: Row(
          children: [
            if (iconAsset != null) ...[
              SettingsIconChip(iconAsset: iconAsset!, accent: false),
              SizedBox(width: l.dp(14)),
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
                      fontSize: l.sp(25),
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                      height: 1.12,
                      letterSpacing: l.sp(-0.2),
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
                        fontSize: l.sp(18),
                        fontWeight: FontWeight.w500,
                        fontVariations: const [FontVariation('wght', 500)],
                        height: 1.2,
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[SizedBox(width: l.dp(12)), trailing!],
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return Pressable(onTap: onTap, child: content);
  }
}

/// Large tappable category tile on the Settings Hub. The oversized tonal glyph
/// acts as a quiet watermark in the corner without competing with the copy.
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
      raised: true,
      onTap: onTap,
      semanticLabel: '$title. $subtitle',
      padding: EdgeInsets.all(l.dp(22)),
      radius: 20,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: l.dp(4),
            bottom: l.dp(4),
            child: IgnorePointer(
              child: AppIcon(
                iconAsset,
                size: l.dp(116),
                color: colors.accent.withValues(
                  alpha: colors.isDark ? 0.055 : 0.065,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: l.dp(64),
                    height: l.dp(64),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(l.dp(16)),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.18),
                        width: l.dp(1.25),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      iconAsset,
                      size: l.dp(34),
                      color: colors.accent,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: l.dp(36),
                    height: l.dp(36),
                    decoration: BoxDecoration(
                      color: colors.surfaceLayer,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.border,
                        width: l.dp(1.25),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      'assets/icons/chevron-right.svg',
                      size: l.dp(18),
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
                  fontSize: l.sp(32),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  height: 1.08,
                  letterSpacing: l.sp(-0.6),
                  color: colors.ink,
                ),
              ),
              SizedBox(height: l.dp(5)),
              Row(
                children: [
                  if (dotColor != null) ...[
                    Container(
                      width: l.dp(9),
                      height: l.dp(9),
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: l.dp(8)),
                  ],
                  Flexible(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(19),
                        fontWeight: FontWeight.w500,
                        fontVariations: const [FontVariation('wght', 500)],
                        height: 1.25,
                        color: colors.inkMuted,
                      ),
                    ),
                  ),
                  if (badge != null) ...[
                    SizedBox(width: l.dp(8)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: l.dp(9),
                        vertical: l.dp(3),
                      ),
                      decoration: BoxDecoration(
                        color: colors.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(l.dp(8)),
                        border: Border.all(
                          color: colors.warning.withValues(alpha: 0.35),
                          width: l.dp(1),
                        ),
                      ),
                      child: Text(
                        badge!,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(16),
                          fontWeight: FontWeight.w700,
                          fontVariations: const [FontVariation('wght', 700)],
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
        ],
      ),
    );
  }
}

/// Shared panel heading style used inside settings screens.
TextStyle settingsTitleStyle(BuildContext context, double size) {
  final l = context.layout;
  return TextStyle(
    fontFamily: 'Manrope',
    fontSize: l.sp(size),
    fontWeight: FontWeight.w700,
    fontVariations: const [FontVariation('wght', 700)],
    height: 1.1,
    letterSpacing: l.sp(-0.2),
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
    fontWeight: FontWeight.w500,
    fontVariations: const [FontVariation('wght', 500)],
    height: 1.25,
    color: color ?? context.colors.inkMuted,
  );
}
