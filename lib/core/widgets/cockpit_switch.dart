import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'pressable.dart';

/// Oversized automotive toggle (112×64 dp at 1280×800).
class CockpitSwitch extends StatelessWidget {
  const CockpitSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticsLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final width = l.dp(112);
    final height = l.dp(64);
    final knob = l.dp(48);
    final active = enabled;
    return Semantics(
      container: true,
      toggled: value,
      enabled: active,
      label: semanticsLabel,
      child: Pressable(
        onTap: active ? () => onChanged(!value) : null,
        pressedScale: 0.96,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: value ? colors.accent : colors.surfaceLayer,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: value ? colors.accent : colors.borderStrong,
                width: l.dp(2.5),
              ),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.all(l.dp(5)),
                child: Container(
                  width: knob,
                  height: knob,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? colors.accentInk : colors.inkMuted,
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.3),
                        blurRadius: l.dp(6),
                        offset: Offset(0, l.dp(2)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
