import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/subpage_shell.dart';
import 'settings_widgets.dart';
import 'update_controller.dart';

class UpdatesSettingsScreen extends StatelessWidget {
  const UpdatesSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final update = context.watch<UpdateController>();
    final available = update.updateAvailable;
    final status = update.installing
        ? 'Downloading update…'
        : update.checking
        ? 'Checking for updates…'
        : available
        ? 'Version ${update.latestVersion} is available.'
        : update.latestVersion != null
        ? 'CarDash Jellyfin ${update.currentVersion} is up to date.'
        : 'Current version ${update.currentVersion}.';
    final detail = update.installMessage ?? update.error;

    return SubpageShell(
      title: 'Updates',
      subtitle: 'Version ${update.currentVersion}',
      body: Align(
        alignment: Alignment.topCenter,
        child: CockpitPanel(
          padding: EdgeInsets.all(l.dp(22)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: l.dp(64),
                    height: l.dp(64),
                    decoration: BoxDecoration(
                      color: available
                          ? colors.accentSoft
                          : colors.surfaceLayer,
                      borderRadius: BorderRadius.circular(l.dp(16)),
                      border: Border.all(
                        color: available
                            ? colors.accent.withValues(alpha: 0.18)
                            : colors.border,
                        width: l.dp(1.25),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      available
                          ? 'assets/icons/cloud.svg'
                          : 'assets/icons/check.svg',
                      size: l.dp(34),
                      color: available ? colors.accent : colors.inkMuted,
                    ),
                  ),
                  SizedBox(width: l.dp(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CarDash Jellyfin updates',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(28),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            letterSpacing: l.sp(-0.4),
                            color: colors.ink,
                          ),
                        ),
                        SizedBox(height: l.dp(3)),
                        Text(
                          status,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(18),
                            fontWeight: FontWeight.w600,
                            fontVariations: const [FontVariation('wght', 600)],
                            color: available ? colors.accent : colors.inkMuted,
                          ),
                        ),
                        if (detail != null) ...[
                          SizedBox(height: l.dp(3)),
                          Text(
                            detail,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(16),
                              fontWeight: FontWeight.w500,
                              fontVariations: const [
                                FontVariation('wght', 500),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (update.checking || update.installing)
                    Padding(
                      padding: EdgeInsets.only(left: l.dp(12)),
                      child: SizedBox(
                        width: l.dp(28),
                        height: l.dp(28),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: colors.accent,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: l.dp(18)),
              const SettingsDivider(),
              SizedBox(height: l.dp(16)),
              Text(
                'Updates download from GitHub releases and open Android’s '
                'installer. Android always asks for confirmation.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(18),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  height: 1.4,
                  color: colors.inkMuted,
                ),
              ),
              SizedBox(height: l.dp(20)),
              Row(
                children: [
                  if (available)
                    CockpitButton(
                      label: update.installing
                          ? 'Downloading…'
                          : 'Update to ${update.latestVersion}',
                      iconAsset: 'assets/icons/cloud.svg',
                      height: l.dp(60),
                      fontSize: l.sp(21),
                      enabled: !update.installing && !update.checking,
                      onTap: update.installUpdate,
                    )
                  else
                    CockpitButton(
                      label: update.checking
                          ? 'Checking…'
                          : 'Check for updates',
                      iconAsset: 'assets/icons/refresh-cw.svg',
                      height: l.dp(60),
                      fontSize: l.sp(21),
                      enabled: !update.checking && !update.installing,
                      onTap: update.check,
                    ),
                  SizedBox(width: l.dp(12)),
                  CockpitButton(
                    label: 'Release page',
                    variant: CockpitButtonVariant.raised,
                    height: l.dp(60),
                    fontSize: l.sp(20),
                    onTap: () async {
                      final opened = await update.openReleasePage();
                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Could not open the release page.'),
                            ),
                          );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
