import 'package:flutter/widgets.dart';

/// Responsive dimensions for the three supported tablet tiers.
@immutable
class LayoutScale {
  const LayoutScale({
    required this.scale,
    required this.outerHorizontal,
    required this.outerVertical,
    required this.gap,
    required this.spineWidth,
    required this.headerHeight,
    required this.ribbonHeight,
    required this.playerWidth,
    this.isCompact = false,
  });

  final double scale;
  final double outerHorizontal;
  final double outerVertical;
  final double gap;
  final double spineWidth;
  final double headerHeight;
  final double ribbonHeight;
  final double playerWidth;
  final bool isCompact;

  /// Standard 10-inch 1280×800 tier.
  static const standard = LayoutScale(
    scale: 1.0,
    outerHorizontal: 18,
    outerVertical: 16,
    gap: 14,
    spineWidth: 108,
    headerHeight: 88,
    ribbonHeight: 84,
    playerWidth: 356,
  );

  /// Wide 16:9 1280×720 tier.
  static const wide = LayoutScale(
    scale: 0.92,
    outerHorizontal: 16,
    outerVertical: 12,
    gap: 12,
    spineWidth: 98,
    headerHeight: 80,
    ribbonHeight: 76,
    playerWidth: 326,
  );

  /// Compact 7–8 inch 1024×600 tier.
  static const compact = LayoutScale(
    scale: 0.80,
    outerHorizontal: 12,
    outerVertical: 10,
    gap: 10,
    spineWidth: 86,
    headerHeight: 72,
    ribbonHeight: 68,
    playerWidth: 284,
    isCompact: true,
  );

  factory LayoutScale.fromSize(Size size) {
    if (size.width >= 1120 && size.height >= 740) return standard;
    if (size.width >= 1120 && size.height < 740) return wide;
    return compact;
  }

  static LayoutScale of(BuildContext context) {
    return LayoutScale.fromSize(MediaQuery.sizeOf(context));
  }

  /// Scales a logical dp dimension from the 1280×800 base design.
  double dp(double value) => value * scale;

  /// Scales a font size from the 1280×800 base design.
  double sp(double value) => value * scale;
}

extension LayoutScaleContext on BuildContext {
  LayoutScale get layout => LayoutScale.of(this);
}
