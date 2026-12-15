import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'status_ribbon.dart';

/// Standard subpage header: back/title group on the left, optional center
/// widget (search or tabs), and the framed StatusRibbon on the right.
class SubpageHeader extends StatelessWidget {
  const SubpageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.center,
    this.titleSize = 46,
  });

  final String title;
  final String? subtitle;
  final Widget? center;
  final double titleSize;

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
              fontWeight: FontWeight.w800,
              fontVariations: const [FontVariation('wght', 800)],
              height: 1.04,
              letterSpacing: l.sp(-1.2),
              color: colors.ink,
            ),
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(width: l.dp(14)),
          Flexible(
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(22),
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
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
          if (center == null)
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: titleBlock),
            )
          else ...[
            Flexible(child: titleBlock),
            SizedBox(width: l.dp(16)),
            Expanded(
              child: Align(alignment: Alignment.center, child: center),
            ),
            SizedBox(width: l.dp(16)),
          ],
          const StatusRibbon(),
        ],
      ),
    );
  }
}
