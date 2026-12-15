import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/subpage_shell.dart';
import '../../data/models/jellyfin_library.dart';
import '../../data/services/jellyfin_library_service.dart';
import '../jellyfin/jellyfin_playback_controller.dart';
import 'jellyfin_controller.dart';
import 'jellyfin_genre_dialog.dart';
import 'settings_widgets.dart';

class PlaybackSettingsScreen extends StatelessWidget {
  const PlaybackSettingsScreen({super.key, this.playback});

  final JellyfinPlaybackController? playback;

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    final colors = context.colors;
    final jellyfin = context.watch<JellyfinController>();

    return SubpageShell(
      title: 'Playback',
      subtitle: 'Streaming, genres & notifications',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 580,
            child: CockpitPanel(
              padding: EdgeInsets.all(l.dp(22)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Streaming quality',
                    style: settingsTitleStyle(context, 24),
                  ),
                  SizedBox(height: l.dp(3)),
                  Text(
                    'Applies to the next album',
                    style: settingsMutedStyle(context, 16),
                  ),
                  SizedBox(height: l.dp(14)),
                  Row(
                    children: [
                      for (
                        var index = 0;
                        index < JellyfinAudioQuality.values.length;
                        index++
                      ) ...[
                        if (index > 0) SizedBox(width: l.dp(8)),
                        Expanded(
                          child: _QualityCard(
                            quality: JellyfinAudioQuality.values[index],
                            selected:
                                jellyfin.audioQuality ==
                                JellyfinAudioQuality.values[index],
                            onTap: () => unawaited(
                              jellyfin.setAudioQuality(
                                JellyfinAudioQuality.values[index],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: l.dp(16)),
                  const SettingsDivider(),
                  SizedBox(height: l.dp(16)),
                  Text(
                    jellyfin.audioQuality.isDirect
                        ? 'Direct plays the original file from your server.'
                        : 'Transcodes to MP3 at ${jellyfin.audioQuality.label}.',
                    style: settingsMutedStyle(context, 17),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      SettingsIconChip(
                        iconAsset: 'assets/icons/info.svg',
                        accent: false,
                      ),
                      SizedBox(width: l.dp(12)),
                      Expanded(
                        child: Text(
                          'The choice applies the next time you start an album.',
                          style: settingsMutedStyle(context, 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: l.gap),
          Expanded(
            flex: 500,
            child: CockpitPanel(
              padding: EdgeInsets.all(l.dp(22)),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Random genres',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: settingsTitleStyle(context, 24),
                          ),
                        ),
                        SizedBox(width: l.dp(12)),
                        CockpitButton(
                          label: 'Edit',
                          height: l.dp(54),
                          fontSize: l.sp(20),
                          padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                          enabled: jellyfin.configured,
                          onTap: jellyfin.configured
                              ? () => _openGenres(context, jellyfin)
                              : null,
                        ),
                      ],
                    ),
                    SizedBox(height: l.dp(12)),
                    _GenreSummary(
                      selections: jellyfin.genreSelections,
                      configured: jellyfin.configured,
                    ),
                    SizedBox(height: l.dp(10)),
                    Text(
                      'Up to 5 genre families feed the Random row.',
                      style: settingsMutedStyle(context, 16),
                    ),
                    SizedBox(height: l.dp(16)),
                    const SettingsDivider(),
                    SizedBox(height: l.dp(16)),
                    _PlaybackNotificationSection(
                      playback: playback,
                      accent: colors.accent,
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

  Future<void> _openGenres(
    BuildContext context,
    JellyfinController jellyfin,
  ) async {
    final library = context.read<JellyfinLibraryService>();
    final result = await showJellyfinGenreDialog(
      context,
      library: library,
      selected: jellyfin.genreSelections,
    );
    if (result == null) return;
    await jellyfin.setGenreSelections(result);
  }
}

class _QualityCard extends StatelessWidget {
  const _QualityCard({
    required this.quality,
    required this.selected,
    required this.onTap,
  });

  final JellyfinAudioQuality quality;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final title = quality.isDirect ? 'Direct' : quality.label.split(' ').first;
    final sublabel = quality.isDirect ? 'Original' : 'kbps';
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Streaming quality ${quality.label}',
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        height: l.dp(92),
        padding: EdgeInsets.symmetric(horizontal: l.dp(8)),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surfaceLayer,
          borderRadius: BorderRadius.circular(l.dp(16)),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: l.dp(selected ? 1.5 : 1.25),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(21),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  height: 1.1,
                  color: colors.ink,
                ),
              ),
              SizedBox(height: l.dp(3)),
              Text(
                sublabel,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(16),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  height: 1.1,
                  color: selected ? colors.accent : colors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenreSummary extends StatelessWidget {
  const _GenreSummary({required this.selections, required this.configured});

  final List<JellyfinGenreSelection> selections;
  final bool configured;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    if (selections.isEmpty) {
      return Text(
        configured
            ? 'Not chosen — the Random row is hidden'
            : 'Pair Jellyfin first',
        style: settingsMutedStyle(
          context,
          17,
          color: configured ? colors.inkMuted : colors.inkDim,
        ),
      );
    }
    return Wrap(
      spacing: l.dp(10),
      runSpacing: l.dp(10),
      children: [
        for (final selection in selections)
          Container(
            height: l.dp(46),
            padding: EdgeInsets.symmetric(horizontal: l.dp(16)),
            decoration: BoxDecoration(
              color: colors.surfaceLayer,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.border, width: l.dp(1.25)),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                selection.label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(19),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: colors.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlaybackNotificationSection extends StatefulWidget {
  const _PlaybackNotificationSection({
    required this.playback,
    required this.accent,
  });

  final JellyfinPlaybackController? playback;
  final Color accent;

  @override
  State<_PlaybackNotificationSection> createState() =>
      _PlaybackNotificationSectionState();
}

class _PlaybackNotificationSectionState
    extends State<_PlaybackNotificationSection>
    with WidgetsBindingObserver {
  bool? _granted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_check());
    }
  }

  Future<void> _check() async {
    final playback = widget.playback;
    if (playback == null) return;
    final granted = await playback.notificationPermissionGranted();
    if (mounted) setState(() => _granted = granted);
  }

  Future<void> _request() async {
    final playback = widget.playback;
    if (playback == null) return;
    final granted = await playback.requestNotificationPermission();
    if (mounted) setState(() => _granted = granted);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final granted = _granted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Playback notifications',
                    style: settingsTitleStyle(context, 24),
                  ),
                  SizedBox(height: l.dp(3)),
                  Text(
                    'Android media controls',
                    style: settingsMutedStyle(context, 16),
                  ),
                ],
              ),
            ),
            SizedBox(width: l.dp(12)),
            if (widget.playback == null)
              Text('Unavailable', style: settingsMutedStyle(context, 16))
            else if (granted == null)
              SizedBox(
                width: l.dp(20),
                height: l.dp(20),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.accent,
                ),
              )
            else if (granted)
              Container(
                height: l.dp(48),
                padding: EdgeInsets.symmetric(horizontal: l.dp(14)),
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.35),
                    width: l.dp(1.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(
                      'assets/icons/check.svg',
                      size: l.dp(18),
                      color: colors.accent,
                    ),
                    SizedBox(width: l.dp(6)),
                    Text(
                      'Allowed',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(18),
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
              )
            else
              CockpitButton(
                label: 'Allow',
                height: l.dp(54),
                fontSize: l.sp(20),
                padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                onTap: () => unawaited(_request()),
              ),
          ],
        ),
        SizedBox(height: l.dp(8)),
        Text(
          granted == true
              ? 'Allowed. Android shows the media controls.'
              : 'Denying it only hides the notification, not playback.',
          style: settingsMutedStyle(context, 16),
        ),
      ],
    );
  }
}
