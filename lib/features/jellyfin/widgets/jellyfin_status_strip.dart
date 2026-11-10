import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';

/// The current time, shown in the top-right corner of the Jellyfin pages.
class JellyfinStatusStrip extends StatefulWidget {
  const JellyfinStatusStrip({super.key});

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
      child: Text(
        time,
        style: theme.textTheme.labelLarge?.copyWith(
          color: colors.ink,
          fontSize: 16,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
