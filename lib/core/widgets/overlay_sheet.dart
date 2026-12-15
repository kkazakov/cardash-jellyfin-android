import 'package:flutter/material.dart';

import '../theme/layout_scale.dart';

/// Full-screen tablet overlay: 16 dp inset on every side, dimmed barrier and
/// a short fade. Replaces phone-style bottom sheets and dialogs for pickers.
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
    barrierColor: barrierColor ?? const Color(0xB3000000),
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
