import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'navigation_spine.dart';
import 'subpage_header.dart';

/// Standard subpage frame: navigation spine, header with status ribbon, body.
class SubpageShell extends StatelessWidget {
  const SubpageShell({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.center,
    this.backLabel = 'Back',
    this.onBack,
    this.titleSize = 46,
  });

  final String title;
  final String? subtitle;
  final Widget? center;
  final Widget body;
  final String backLabel;
  final VoidCallback? onBack;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Scaffold(
      backgroundColor: colors.canvas,
      body: DecoratedBox(
        decoration: homeBackground(colors, Theme.of(context).brightness),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: l.outerHorizontal,
              vertical: l.outerVertical,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NavigationSpine(
                  backLabel: backLabel,
                  onBack: onBack ?? () => Navigator.of(context).maybePop(),
                  onHome: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                ),
                SizedBox(width: l.gap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SubpageHeader(
                        title: title,
                        subtitle: subtitle,
                        center: center,
                        titleSize: titleSize,
                      ),
                      SizedBox(height: l.gap),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
