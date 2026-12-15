import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'subpage_header.dart';

/// Standard subpage frame: header with Back/title/status ribbon, then body
/// using the full available width.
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SubpageHeader(
                  title: title,
                  subtitle: subtitle,
                  center: center,
                  titleSize: titleSize,
                  backLabel: backLabel,
                  onBack: onBack ?? () => Navigator.of(context).maybePop(),
                ),
                SizedBox(height: l.gap),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
