import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';

/// Framed top-right status ribbon. CarDash Jellyfin keeps it time-only because
/// speed and temperature are launcher telemetry that this app intentionally
/// does not include.
class StatusRibbon extends StatefulWidget {
  const StatusRibbon({super.key});

  @override
  State<StatusRibbon> createState() => _StatusRibbonState();
}

class _StatusRibbonState extends State<StatusRibbon> {
  DateTime _now = DateTime.now();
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
    final l = context.layout;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale))
        .format(_now);

    return SizedBox(
      height: l.ribbonHeight,
      child: Container(
        key: const ValueKey('status-ribbon'),
        padding: EdgeInsets.symmetric(horizontal: l.dp(22)),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(l.dp(26)),
          border: Border.all(color: colors.borderStrong, width: l.dp(2)),
        ),
        alignment: Alignment.center,
        child: Text(
          time,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: l.sp(36),
            fontWeight: FontWeight.w800,
            fontVariations: const [FontVariation('wght', 800)],
            height: 1,
            color: colors.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
