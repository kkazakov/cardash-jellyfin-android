import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/pressable.dart';

class JellyfinBackButton extends StatelessWidget {
  const JellyfinBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          // The dashboard is the first route; Back leaves the app.
          SystemNavigator.pop();
        }
      },
      semanticLabel: 'Back',
      pressedScale: 0.92,
      child: Container(
        width: 83,
        height: 83,
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
        alignment: Alignment.center,
        child: AppIcon(
          'assets/icons/arrow-left.svg',
          size: 36,
          color: colors.ink,
        ),
      ),
    );
  }
}
