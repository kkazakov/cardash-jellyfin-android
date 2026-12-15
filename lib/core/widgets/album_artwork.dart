import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_icon.dart';

/// Album artwork with a deterministic offline placeholder. Real covers load
/// from Jellyfin when an image URL is available; otherwise a tonal plate with
/// a headphones glyph keeps rows legible without network access.
class AlbumArtwork extends StatelessWidget {
  const AlbumArtwork({
    super.key,
    required this.seed,
    this.imageUrl,
    this.headers,
    this.radius = 24,
    this.borderColor,
    this.borderWidth = 2,
    this.iconSize = 42,
    this.showBorder = true,
  });

  final String seed;
  final String? imageUrl;
  final Map<String, String>? headers;
  final double radius;
  final Color? borderColor;
  final double borderWidth;
  final double iconSize;
  final bool showBorder;

  static const _palettes = <List<Color>>[
    [Color(0xFF3A1D24), Color(0xFF8A2F3B)],
    [Color(0xFF14233F), Color(0xFFE07A3F)],
    [Color(0xFF1B3A3A), Color(0xFF77A9A4)],
    [Color(0xFF2A1D4A), Color(0xFF7A5BC7)],
    [Color(0xFF1D2B22), Color(0xFF4E8A6B)],
    [Color(0xFF3A2A18), Color(0xFFC98A3E)],
  ];

  List<Color> get _palette {
    var hash = 2166136261;
    for (final unit in seed.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return _palettes[hash % _palettes.length];
  }

  Widget _placeholder(BuildContext context) {
    final colors = context.colors;
    final palette = _palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -iconSize * 0.9,
            bottom: -iconSize * 0.9,
            child: Container(
              width: iconSize * 3.2,
              height: iconSize * 3.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -iconSize * 0.4,
            top: -iconSize * 0.5,
            child: Container(
              width: iconSize * 1.8,
              height: iconSize * 1.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.12),
              ),
            ),
          ),
          Center(
            child: Container(
              width: iconSize * 1.9,
              height: iconSize * 1.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                'assets/icons/headphones.svg',
                size: iconSize,
                color: Colors.white.withValues(alpha: 0.86),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.all(iconSize * 0.22),
                child: Container(
                  width: iconSize * 0.28,
                  height: iconSize * 0.28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.accent.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radiusValue = BorderRadius.circular(radius);
    final child = imageUrl == null
        ? _placeholder(context)
        : Image.network(
            imageUrl!,
            headers: headers,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => _placeholder(context),
          );
    final border = showBorder
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radiusValue,
              border: Border.all(
                color: borderColor ?? colors.borderStrong,
                width: borderWidth,
              ),
            ),
          )
        : null;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: radiusValue,
          child: ColoredBox(color: colors.surfaceLayer, child: child),
        ),
        if (border != null) IgnorePointer(child: border),
      ],
    );
  }
}
