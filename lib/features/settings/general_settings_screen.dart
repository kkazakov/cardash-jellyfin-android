import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_version.dart';
import '../../core/display_controller.dart';
import '../../core/theme/accent_choice.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/theme_preference.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/cockpit_switch.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/subpage_shell.dart';
import 'settings_widgets.dart';

class GeneralSettingsScreen extends StatelessWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    final theme = context.watch<ThemeController>();
    final display = context.watch<DisplayController>();

    return SubpageShell(
      title: 'General',
      subtitle: 'Appearance & display',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 574,
            child: CockpitPanel(
              padding: EdgeInsets.all(l.dp(22)),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('Theme', style: _titleStyle(context, 24)),
                        const Spacer(),
                        Text(
                          theme.preference == ThemePreference.automatic
                              ? 'Auto schedule'
                              : (theme.preference == ThemePreference.dark
                                    ? 'Dark'
                                    : 'Light'),
                          style: _valueStyle(context),
                        ),
                      ],
                    ),
                    SizedBox(height: l.dp(12)),
                    Row(
                      children: [
                        Expanded(
                          child: _ThemeChoiceCard(
                            label: 'Light',
                            iconAsset: 'assets/icons/sun.svg',
                            selected: theme.preference == ThemePreference.light,
                            onTap: () =>
                                theme.setPreference(ThemePreference.light),
                          ),
                        ),
                        SizedBox(width: l.dp(10)),
                        Expanded(
                          child: _ThemeChoiceCard(
                            label: 'Dark',
                            iconAsset: 'assets/icons/moon.svg',
                            selected: theme.preference == ThemePreference.dark,
                            onTap: () =>
                                theme.setPreference(ThemePreference.dark),
                          ),
                        ),
                        SizedBox(width: l.dp(10)),
                        Expanded(
                          child: _ThemeChoiceCard(
                            label: 'Auto',
                            iconAsset: 'assets/icons/clock.svg',
                            selected:
                                theme.preference == ThemePreference.automatic,
                            onTap: () =>
                                theme.setPreference(ThemePreference.automatic),
                          ),
                        ),
                      ],
                    ),
                    if (theme.preference == ThemePreference.automatic) ...[
                      SizedBox(height: l.dp(10)),
                      Row(
                        children: [
                          Expanded(
                            child: _SchedulePill(
                              label: 'Dark',
                              iconAsset: 'assets/icons/moon.svg',
                              time: _formatMinutes(
                                context,
                                theme.nightStartMinutes,
                              ),
                              onTap: () =>
                                  _pickTime(context, theme, start: true),
                            ),
                          ),
                          SizedBox(width: l.dp(10)),
                          Expanded(
                            child: _SchedulePill(
                              label: 'Light',
                              iconAsset: 'assets/icons/sun.svg',
                              time: _formatMinutes(
                                context,
                                theme.nightEndMinutes,
                              ),
                              onTap: () =>
                                  _pickTime(context, theme, start: false),
                            ),
                          ),
                        ],
                      ),
                    ],
                    SizedBox(height: l.dp(16)),
                    const SettingsDivider(),
                    SizedBox(height: l.dp(16)),
                    Row(
                      children: [
                        Text('Accent color', style: _titleStyle(context, 24)),
                        const Spacer(),
                        Text(theme.accent.label, style: _valueStyle(context)),
                      ],
                    ),
                    SizedBox(height: l.dp(12)),
                    _AccentSelector(
                      selected: theme.accent,
                      onSelected: theme.setAccent,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: l.gap),
          Expanded(
            flex: 540,
            child: CockpitPanel(
              padding: EdgeInsets.symmetric(
                horizontal: l.dp(22),
                vertical: l.dp(6),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _GeneralToggleRow(
                      iconAsset: 'assets/icons/clock.svg',
                      title: 'Keep screen awake',
                      subtitle: 'Prevent display sleep while driving',
                      child: CockpitSwitch(
                        value: display.keepScreenOn,
                        semanticsLabel: display.keepScreenOn
                            ? 'Allow the display to sleep'
                            : 'Prevent CarDash Jellyfin from sleeping',
                        onChanged: display.setKeepScreenOn,
                      ),
                    ),
                    const SettingsDivider(),
                    _GeneralInfoRow(
                      iconAsset: 'assets/icons/moon.svg',
                      title: 'Night window',
                      subtitle: theme.preference == ThemePreference.automatic
                          ? 'Dark ${_formatMinutes(context, theme.nightStartMinutes)} · '
                                'Light ${_formatMinutes(context, theme.nightEndMinutes)}'
                          : 'Manual theme selected',
                    ),
                    const SettingsDivider(),
                    _GeneralInfoRow(
                      iconAsset: 'assets/icons/headphones.svg',
                      title: 'CarDash Jellyfin',
                      subtitle: 'Version $appVersion · Android 10+',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _titleStyle(BuildContext context, double size) {
    final l = context.layout;
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: l.sp(size),
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
      height: 1.1,
      letterSpacing: l.sp(-0.2),
      color: context.colors.ink,
    );
  }

  TextStyle _valueStyle(BuildContext context) {
    final l = context.layout;
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: l.sp(18),
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 600)],
      color: context.colors.accent,
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    ThemeController controller, {
    required bool start,
  }) async {
    final minutes = start
        ? controller.nightStartMinutes
        : controller.nightEndMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      helpText: start ? 'Dark from' : 'Light from',
      builder: (pickerContext, child) {
        final theme = Theme.of(pickerContext);
        return Theme(
          data: theme.copyWith(
            textTheme: theme.textTheme.copyWith(
              headlineMedium: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 32 * LayoutScale.textScale,
              ),
              titleLarge: theme.textTheme.titleLarge?.copyWith(
                fontSize: 22 * LayoutScale.textScale,
              ),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: theme.colorScheme.surface,
              dialBackgroundColor: theme.colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    final newValue = picked.hour * 60 + picked.minute;
    await controller.setNightWindow(
      startMinutes: start ? newValue : controller.nightStartMinutes,
      endMinutes: start ? controller.nightEndMinutes : newValue,
    );
  }

  String _formatMinutes(BuildContext context, int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }
}

class _ThemeChoiceCard extends StatelessWidget {
  const _ThemeChoiceCard({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Theme ${label.toLowerCase()}',
      pressedScale: 0.97,
      child: Container(
        height: l.dp(104),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surfaceLayer,
          borderRadius: BorderRadius.circular(l.dp(16)),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: l.dp(selected ? 1.5 : 1.25),
          ),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                iconAsset,
                size: l.dp(26),
                color: selected ? colors.accent : colors.inkMuted,
              ),
              SizedBox(height: l.dp(8)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(21),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: selected ? colors.ink : colors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SchedulePill extends StatelessWidget {
  const _SchedulePill({
    required this.label,
    required this.iconAsset,
    required this.time,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: '$label from $time',
      pressedScale: 0.97,
      child: Container(
        height: l.dp(60),
        padding: EdgeInsets.symmetric(horizontal: l.dp(16)),
        decoration: BoxDecoration(
          color: colors.surfaceLayer,
          borderRadius: BorderRadius.circular(l.dp(14)),
          border: Border.all(color: colors.border, width: l.dp(1.25)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(iconAsset, size: l.dp(20), color: colors.inkMuted),
              SizedBox(width: l.dp(8)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(17),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  color: colors.inkMuted,
                ),
              ),
              SizedBox(width: l.dp(10)),
              Text(
                time,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(20),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: colors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentSelector extends StatelessWidget {
  const _AccentSelector({required this.selected, required this.onSelected});

  final AccentChoice selected;
  final ValueChanged<AccentChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final brightness = Theme.of(context).brightness;
    return Row(
      children: [
        for (final choice in AccentChoice.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: choice == selected,
              label: '${choice.label} accent',
              child: Pressable(
                onTap: () => onSelected(choice),
                pressedScale: 0.94,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: l.dp(52),
                      height: l.dp(52),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: choice.accentFor(brightness),
                        border: Border.all(
                          color: choice == selected
                              ? colors.ink
                              : colors.border,
                          width: l.dp(choice == selected ? 2.25 : 1.25),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: choice == selected
                          ? Icon(
                              Icons.check_rounded,
                              size: l.dp(26),
                              color: choice.inkFor(brightness),
                            )
                          : null,
                    ),
                    SizedBox(height: l.dp(5)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        choice.label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(17),
                          fontWeight: choice == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontVariations: [
                            FontVariation(
                              'wght',
                              choice == selected ? 700 : 500,
                            ),
                          ],
                          color: choice == selected
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GeneralToggleRow extends StatelessWidget {
  const _GeneralToggleRow({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String iconAsset;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(14)),
      child: Row(
        children: [
          SettingsIconChip(iconAsset: iconAsset, accent: false),
          SizedBox(width: l.dp(14)),
          Expanded(child: _rowText(context, title, subtitle, colors)),
          SizedBox(width: l.dp(10)),
          child,
        ],
      ),
    );
  }
}

class _GeneralInfoRow extends StatelessWidget {
  const _GeneralInfoRow({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
  });

  final String iconAsset;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(14)),
      child: Row(
        children: [
          SettingsIconChip(iconAsset: iconAsset, accent: false),
          SizedBox(width: l.dp(14)),
          Expanded(child: _rowText(context, title, subtitle, colors)),
        ],
      ),
    );
  }
}

Widget _rowText(
  BuildContext context,
  String title,
  String subtitle,
  AppColors colors,
) {
  final l = context.layout;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: l.sp(24),
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation('wght', 700)],
          height: 1.12,
          letterSpacing: l.sp(-0.2),
          color: colors.ink,
        ),
      ),
      SizedBox(height: l.dp(3)),
      Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: l.sp(16),
          fontWeight: FontWeight.w500,
          fontVariations: const [FontVariation('wght', 500)],
          color: colors.inkMuted,
        ),
      ),
    ],
  );
}
