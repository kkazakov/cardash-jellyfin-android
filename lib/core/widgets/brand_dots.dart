import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Three-by-three accent dot mark used on the navigation spine and lock screens.
class BrandDots extends StatelessWidget {
  const BrandDots({super.key, this.size = 8, this.gap = 5, this.color});

  final double size;
  final double gap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dotColor = color ?? context.colors.accent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < 3; row++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var column = 0; column < 3; column++) ...[
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (column < 2) SizedBox(width: gap),
              ],
            ],
          ),
          if (row < 2) SizedBox(height: gap),
        ],
      ],
    );
  }
}
