import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'cockpit_button.dart';
import 'status_ribbon.dart';

/// Standard subpage header: Back button + title group on the left, optional
/// center widget, and the framed StatusRibbon on the right.
class SubpageHeader extends StatelessWidget {
  const SubpageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.center,
    this.titleSize = 44,
    this.onBack,
    this.backLabel = 'Back',
  });

  final String title;
  final String? subtitle;
  final Widget? center;
  final double titleSize;
  final VoidCallback? onBack;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;

    final titleBlock = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(titleSize),
              fontWeight: FontWeight.w700,
              fontVariations: const [FontVariation('wght', 700)],
              height: 1.04,
              letterSpacing: l.sp(-1.1),
              color: colors.ink,
            ),
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(width: l.dp(12)),
          Flexible(
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(18),
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
                height: 1.15,
                color: colors.inkMuted,
              ),
            ),
          ),
        ],
      ],
    );

    return SizedBox(
      height: l.headerHeight,
      child: Row(
        children: [
          if (onBack != null) ...[
            CockpitButton(
              label: backLabel,
              iconAsset: 'assets/icons/arrow-left.svg',
              variant: CockpitButtonVariant.raised,
              height: l.dp(56),
              fontSize: l.sp(21),
              iconSize: l.dp(24),
              padding: EdgeInsets.symmetric(horizontal: l.dp(16)),
              onTap: onBack,
            ),
            SizedBox(width: l.dp(16)),
          ],
          if (center == null)
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: titleBlock),
            )
          else ...[
            Flexible(child: titleBlock),
            SizedBox(width: l.dp(14)),
            Expanded(
              child: Align(alignment: Alignment.center, child: center),
            ),
            SizedBox(width: l.dp(14)),
          ],
          const StatusRibbon(),
        ],
      ),
    );
  }
}
