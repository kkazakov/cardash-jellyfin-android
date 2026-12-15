import 'package:flutter/widgets.dart';

/// Responsive dimensions for the three supported tablet tiers.
@immutable
class LayoutScale {
  const LayoutScale({
    required this.scale,
    required this.outerHorizontal,
    required this.outerVertical,
    required this.gap,
    required this.headerHeight,
    required this.ribbonHeight,
    required this.playerWidth,
    this.isCompact = false,
  });

  final double scale;
  final double outerHorizontal;
  final double outerVertical;
  final double gap;
  final double headerHeight;
  final double ribbonHeight;
  final double playerWidth;
  final bool isCompact;

  /// Global interface text multiplier. Kept mild so layout positions stay
  /// unchanged while dashboard-distance legibility improves.
  static const double textScale = 1.12;

  /// Positive font sizes never render below this value.
  static const double captionFloor = 18;

  /// Standard 10-inch 1280×800 tier.
  static const LayoutScale standard = LayoutScale(
    scale: 1.0,
    outerHorizontal: 18,
    outerVertical: 16,
    gap: 12,
    headerHeight: 84,
    ribbonHeight: 74,
    playerWidth: 356,
  );

  /// Wide 16:9 1280×720 tier.
  static const LayoutScale wide = LayoutScale(
    scale: 0.92,
    outerHorizontal: 16,
    outerVertical: 12,
    gap: 11,
    headerHeight: 74,
    ribbonHeight: 64,
    playerWidth: 326,
  );

  /// Compact 1024×600 tier, including lower-resolution 10-inch head units.
  static const LayoutScale compact = LayoutScale(
    scale: 0.82,
    outerHorizontal: 12,
    outerVertical: 10,
    gap: 10,
    headerHeight: 66,
    ribbonHeight: 60,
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

  /// Scales a font size from the 1280×800 base design, applies the interface
  /// text multiplier and keeps captions readable at dashboard distance.
  /// Negative tracking values keep only the layout scale so spacing stays
  /// stable.
  static double scaledFont(double value, double scale, [double? minSize]) {
    if (value <= 0) return value * scale;
    final scaled = value * scale * textScale;
    final minimum = minSize ?? captionFloor;
    return scaled < minimum ? minimum : scaled;
  }

  double sp(double value) => scaledFont(value, scale);
}

extension LayoutScaleContext on BuildContext {
  LayoutScale get layout => LayoutScale.of(this);
}
