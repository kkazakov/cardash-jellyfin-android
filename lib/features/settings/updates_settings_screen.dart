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
          padding: EdgeInsets.all(l.dp(28)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: l.dp(92),
                    height: l.dp(92),
                    decoration: BoxDecoration(
                      color: available
                          ? colors.accentSoft
                          : colors.surfaceLayer,
                      borderRadius: BorderRadius.circular(l.dp(26)),
                      border: Border.all(
                        color: available
                            ? colors.accent.withValues(alpha: 0.35)
                            : colors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      available
                          ? 'assets/icons/cloud.svg'
                          : 'assets/icons/check.svg',
                      size: l.dp(48),
                      color: available ? colors.accent : colors.inkMuted,
                    ),
                  ),
                  SizedBox(width: l.dp(20)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CarDash Jellyfin updates',
                          style: settingsTitleStyle(context, 36),
                        ),
                        SizedBox(height: l.dp(4)),
                        Text(
                          status,
                          style: settingsMutedStyle(
                            context,
                            24,
                            color: available ? colors.accent : colors.inkMuted,
                          ),
                        ),
                        if (detail != null) ...[
                          SizedBox(height: l.dp(4)),
                          Text(detail, style: settingsMutedStyle(context, 21)),
                        ],
                      ],
                    ),
                  ),
                  if (update.checking || update.installing)
                    Padding(
                      padding: EdgeInsets.only(left: l.dp(16)),
                      child: SizedBox(
                        width: l.dp(34),
                        height: l.dp(34),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: colors.accent,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: l.dp(24)),
              Divider(color: colors.border, thickness: l.dp(2)),
              SizedBox(height: l.dp(20)),
              Text(
                'Updates download from GitHub releases and open Android’s '
                'installer. Android always asks for confirmation.',
                style: settingsMutedStyle(context, 22),
              ),
              SizedBox(height: l.dp(24)),
              Row(
                children: [
                  if (available)
                    CockpitButton(
                      label: update.installing
                          ? 'Downloading…'
                          : 'Update to ${update.latestVersion}',
                      iconAsset: 'assets/icons/cloud.svg',
                      height: l.dp(84),
                      fontSize: l.sp(26),
                      enabled: !update.installing && !update.checking,
                      onTap: update.installUpdate,
                    )
                  else
                    CockpitButton(
                      label: update.checking
                          ? 'Checking…'
                          : 'Check for updates',
                      iconAsset: 'assets/icons/refresh-cw.svg',
                      height: l.dp(84),
                      fontSize: l.sp(26),
                      enabled: !update.checking && !update.installing,
                      onTap: update.check,
                    ),
                  SizedBox(width: l.dp(14)),
                  CockpitButton(
                    label: 'Release page',
                    variant: CockpitButtonVariant.raised,
                    height: l.dp(84),
                    fontSize: l.sp(25),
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
