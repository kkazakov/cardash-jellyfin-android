import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/pressable.dart';

/// Time and a Home shortcut for the Jellyfin pages. The dashboard is the first
/// route, so its own Home button would be a no-op and is hidden there.
class JellyfinStatusStrip extends StatefulWidget {
  const JellyfinStatusStrip({super.key, this.showHome = true});

  final bool showHome;

  @override
  State<JellyfinStatusStrip> createState() => _JellyfinStatusStripState();
}

class _JellyfinStatusStripState extends State<JellyfinStatusStrip> {
  late DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  void _scheduleTick() {
    _timer?.cancel();
    final now = DateTime.now();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(const Duration(minutes: 1));
    _timer = Timer(next.difference(now) + const Duration(milliseconds: 80), () {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale))
        .format(_now);

    return Container(
      key: const ValueKey('jellyfin-status-strip'),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.ink,
              fontSize: 16,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (widget.showHome) ...[
            const SizedBox(width: 10),
            Pressable(
              onTap: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              semanticLabel: 'Go to home',
              pressedScale: 0.92,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.surfaceStrong,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.border),
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  'assets/icons/home.svg',
                  size: 21,
                  color: colors.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
