import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Compact three-bar equalizer mark shown on the active track or album card.
class MiniEqualizer extends StatelessWidget {
  const MiniEqualizer({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final barColor = color ?? context.colors.accent;
    final heights = [0.55, 0.95, 0.7];
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < heights.length; i++) ...[
              Container(
                width: size * 0.2,
                height: size * heights[i],
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(size * 0.1),
                ),
              ),
              if (i < heights.length - 1) SizedBox(width: size * 0.14),
            ],
          ],
        ),
      ),
    );
  }
}
