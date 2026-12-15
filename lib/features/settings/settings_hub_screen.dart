import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_version.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/theme_preference.dart';
import '../../core/widgets/subpage_shell.dart';
import '../jellyfin/jellyfin_playback_controller.dart';
import 'general_settings_screen.dart';
import 'jellyfin_controller.dart';
import 'jellyfin_detail_screen.dart';
import 'playback_settings_screen.dart';
import 'settings_widgets.dart';
import 'update_controller.dart';
import 'updates_settings_screen.dart';

/// Four-tile Settings Hub: General, Jellyfin, Playback and Updates.
class SettingsHubScreen extends StatelessWidget {
  const SettingsHubScreen({super.key, this.playback});

  final JellyfinPlaybackController? playback;

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    final colors = context.colors;
    final theme = context.watch<ThemeController>();
    final jellyfin = context.watch<JellyfinController>();
    final update = context.watch<UpdateController>();

    final themeLabel = switch (theme.preference) {
      ThemePreference.automatic => 'Auto',
      ThemePreference.dark => 'Dark',
      ThemePreference.light => 'Light',
    };
    final quality = jellyfin.audioQuality;
    final genres = jellyfin.genreSelections.length;
    final playbackSubtitle =
        '${quality.isDirect ? 'Direct' : quality.label} · '
        '${genres == 0 ? 'No genres' : '$genres ${genres == 1 ? 'genre' : 'genres'}'}';
    final serverName = jellyfin.serverName?.trim();
    final jellyfinSubtitle = jellyfin.connected
        ? (serverName == null || serverName.isEmpty
              ? 'Connected'
              : 'Connected · $serverName')
        : jellyfin.needsRepair
        ? 'Pairing needed'
        : jellyfin.statusLabel;
    final jellyfinDot = jellyfin.connected
        ? colors.accent
        : (jellyfin.needsRepair || jellyfin.status == JellyfinStatus.error)
        ? colors.danger
        : jellyfin.status == JellyfinStatus.offline
        ? colors.warning
        : null;

    final tiles = <Widget>[
      SettingsHubTile(
        title: 'General',
        subtitle: '$themeLabel theme · ${theme.accent.label} accent',
        iconAsset: 'assets/icons/sliders-horizontal.svg',
        onTap: () => _open(context, const GeneralSettingsScreen()),
      ),
      SettingsHubTile(
        title: 'Jellyfin',
        subtitle: jellyfinSubtitle,
        iconAsset: 'assets/icons/headphones.svg',
        dotColor: jellyfinDot,
        onTap: () => _open(context, const JellyfinDetailScreen()),
      ),
      SettingsHubTile(
        title: 'Playback',
        subtitle: playbackSubtitle,
        iconAsset: 'assets/icons/music.svg',
        dotColor: jellyfin.configured ? colors.accent : null,
        onTap: () => _open(context, PlaybackSettingsScreen(playback: playback)),
      ),
      SettingsHubTile(
        title: 'Updates',
        subtitle: 'Version $appVersion',
        badge: update.updateAvailable && update.latestVersion != null
            ? '${update.latestVersion} ready'
            : null,
        iconAsset: 'assets/icons/cloud.svg',
        dotColor: update.updateAvailable ? colors.warning : null,
        onTap: () => _open(context, const UpdatesSettingsScreen()),
      ),
    ];

    return SubpageShell(
      title: 'Settings',
      subtitle: 'CarDash Jellyfin',
      onBack: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          SystemNavigator.pop();
        }
      },
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gap = l.dp(16);
          final tileWidth = (constraints.maxWidth - gap) / 2;
          final tileHeight = (constraints.maxHeight - gap) / 2;
          Widget cell(Widget child) =>
              SizedBox(width: tileWidth, height: tileHeight, child: child);
          return Column(
            children: [
              Row(
                children: [
                  cell(tiles[0]),
                  SizedBox(width: gap),
                  cell(tiles[1]),
                ],
              ),
              SizedBox(height: gap),
              Row(
                children: [
                  cell(tiles[2]),
                  SizedBox(width: gap),
                  cell(tiles[3]),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
