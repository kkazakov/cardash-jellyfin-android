import 'package:flutter/material.dart';

import '../theme/layout_scale.dart';

/// Full-screen tablet overlay: inset panel, dimmed barrier and a short fade.
Future<T?> showHorizonOverlay<T>(
  BuildContext context,
  WidgetBuilder builder, {
  Color? barrierColor,
  bool barrierDismissible = true,
}) {
  final l = context.layout;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Close',
    barrierColor: barrierColor ?? const Color(0xCC04070B),
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (overlayContext, _, _) => Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.all(l.dp(16)),
        child: builder(overlayContext),
      ),
    ),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
