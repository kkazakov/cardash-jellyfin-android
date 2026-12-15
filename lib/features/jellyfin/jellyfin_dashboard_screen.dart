import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/album_artwork.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/mini_equalizer.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/status_ribbon.dart';
import '../../data/models/jellyfin_library.dart';
import '../../data/models/media_playback.dart';
import '../../data/services/jellyfin_library_service.dart';
import '../home/system_controller.dart';
import '../settings/jellyfin_controller.dart';
import '../settings/update_controller.dart';
import 'duration_format.dart';
import 'jellyfin_album_screen.dart';
import 'jellyfin_dashboard_controller.dart';
import 'jellyfin_playback_controller.dart';

class JellyfinDashboardScreen extends StatelessWidget {
  const JellyfinDashboardScreen({
    super.key,
    this.openAlbum,
    this.onOpenSettings,
  });

  /// When set, the album page is pushed once the dashboard is mounted.
  final JellyfinAlbum? openAlbum;

  /// Opens the Settings hub. Null in widget tests and when the dashboard is
  /// embedded without an app-level navigator.
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final controller = JellyfinDashboardController(
          library: context.read<JellyfinLibraryService>(),
          jellyfin: context.read<JellyfinController>(),
        );
        unawaited(controller.load());
        return controller;
      },
      child: _JellyfinDashboardRoute(
        openAlbum: openAlbum,
        onOpenSettings: onOpenSettings,
      ),
    );
  }
}

class _JellyfinDashboardRoute extends StatefulWidget {
  const _JellyfinDashboardRoute({this.openAlbum, this.onOpenSettings});

  final JellyfinAlbum? openAlbum;
  final VoidCallback? onOpenSettings;

  @override
  State<_JellyfinDashboardRoute> createState() =>
      _JellyfinDashboardRouteState();
}

class _JellyfinDashboardRouteState extends State<_JellyfinDashboardRoute> {
  @override
  void initState() {
    super.initState();
    final album = widget.openAlbum;
    if (album == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => JellyfinAlbumScreen(album: album),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return _JellyfinDashboardBody(onOpenSettings: widget.onOpenSettings);
  }
}

enum _JellyfinTab { albums, favorites }

class _JellyfinDashboardBody extends StatefulWidget {
  const _JellyfinDashboardBody({this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  State<_JellyfinDashboardBody> createState() => _JellyfinDashboardBodyState();
}

class _JellyfinDashboardBodyState extends State<_JellyfinDashboardBody> {
  _JellyfinTab _tab = _JellyfinTab.albums;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final theme = Theme.of(context);
    final dashboard = context.watch<JellyfinDashboardController>();
    final playback = context.watch<JellyfinPlaybackController>();
    final system = context.watch<SystemController>();
    final jellyfin = context.watch<JellyfinController>();
    final library = context.read<JellyfinLibraryService>();

    final currentAlbum = playback.currentAlbum;
    final currentId = currentAlbum?.id;
    final currentPlaying = playback.playing || playback.buffering;
    final headers = library.imageHeaders;
    String? imageFor(JellyfinAlbum album) =>
        library.imageUrl(album.id, album.imageTag)?.toString();

    Widget favoritesBody() {
      final error = dashboard.favoritesError;
      if (error != null) {
        return _DashboardError(
          message: error,
          onRetry: () => unawaited(dashboard.retryFavorites()),
        );
      }
      if (dashboard.favoritesLoading && !dashboard.favoritesLoaded) {
        return const Center(child: CircularProgressIndicator());
      }
      if (dashboard.favorites.isEmpty) {
        return Center(
          child: Text(
            'No favorites',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(28),
              fontWeight: FontWeight.w700,
              fontVariations: const [FontVariation('wght', 700)],
              color: colors.inkMuted,
            ),
          ),
        );
      }
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: l.dp(8)),
        child: _AlbumGrid(
          albums: dashboard.favorites,
          imageFor: imageFor,
          headers: headers,
          currentAlbumId: currentId,
          currentPlaying: currentPlaying,
          onPlay: (album) => _openAlbum(context, dashboard, playback, album),
        ),
      );
    }

    Widget albumsBody() {
      if (dashboard.loading && !dashboard.hasLoaded) {
        return const Center(child: CircularProgressIndicator());
      }
      final error = dashboard.error;
      if (error != null) {
        return _DashboardError(
          message: error,
          onRetry: () => unawaited(dashboard.retry()),
        );
      }
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: l.dp(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AlbumSection(
              title: 'Recently played',
              albums: dashboard.latestPlayed,
              emptyText: 'Nothing played yet.',
              imageFor: imageFor,
              headers: headers,
              currentAlbumId: currentId,
              currentPlaying: currentPlaying,
              onPlay: (album) =>
                  _openAlbum(context, dashboard, playback, album),
            ),
            SizedBox(height: l.dp(16)),
            _AlbumSection(
              title: 'Recently added',
              albums: dashboard.latestAdded,
              emptyText: 'No albums added yet.',
              imageFor: imageFor,
              headers: headers,
              currentAlbumId: currentId,
              currentPlaying: currentPlaying,
              onPlay: (album) =>
                  _openAlbum(context, dashboard, playback, album),
            ),
            SizedBox(height: l.dp(16)),
            _AlbumSection(
              title: 'Random',
              albums: dashboard.random,
              emptyText: dashboard.hasGenres
                  ? 'No albums for the selected genres.'
                  : 'Choose up to 5 genres in Settings.',
              error: dashboard.randomError,
              imageFor: imageFor,
              headers: headers,
              currentAlbumId: currentId,
              currentPlaying: currentPlaying,
              onPlay: (album) => _openAlbum(
                context,
                dashboard,
                playback,
                album,
                shuffleAfter: true,
              ),
            ),
          ],
        ),
      );
    }

    Widget tabsRow() {
      Widget tabItem({
        required String label,
        required _JellyfinTab value,
        String? iconAsset,
        bool enabled = true,
      }) {
        final isSelected = _tab == value;
        final fg = !enabled
            ? colors.inkDim
            : isSelected
            ? colors.accentInk
            : colors.inkMuted;
        final item = AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          height: l.dp(52),
          padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
          decoration: BoxDecoration(
            color: isSelected && enabled ? colors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconAsset != null) ...[
                  AppIcon(iconAsset, size: l.dp(24), color: fg),
                  SizedBox(width: l.dp(8)),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(21),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontVariations: [
                      FontVariation('wght', isSelected ? 700 : 500),
                    ],
                    height: 1.1,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        );
        if (!enabled) return item;
        return Pressable(
          onTap: () {
            setState(() => _tab = value);
            if (value == _JellyfinTab.favorites) {
              unawaited(dashboard.loadFavorites());
            }
          },
          semanticLabel: label,
          pressedScale: 0.96,
          child: item,
        );
      }

      return SizedBox(
        height: l.dp(62),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.all(l.dp(4)),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: colors.borderStrong,
                        width: l.dp(1.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        tabItem(label: 'Albums', value: _JellyfinTab.albums),
                        SizedBox(width: l.dp(4)),
                        tabItem(
                          label: 'Favorites',
                          value: _JellyfinTab.favorites,
                          iconAsset: 'assets/icons/heart.svg',
                        ),
                        SizedBox(width: l.dp(4)),
                        Container(
                          height: l.dp(52),
                          padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: colors.borderStrong.withValues(alpha: 0.4),
                              width: l.dp(1.25),
                            ),
                          ),
                          child: Text(
                            'Artists',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(21),
                              fontWeight: FontWeight.w500,
                              fontVariations: const [
                                FontVariation('wght', 500),
                              ],
                              color: colors.inkDim,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: l.dp(12)),
            CockpitButton(
              label: dashboard.randomLoading ? 'Shuffling…' : 'Shuffle',
              iconAsset: 'assets/icons/refresh-cw.svg',
              variant: CockpitButtonVariant.raised,
              height: l.dp(54),
              fontSize: l.sp(20),
              iconSize: l.dp(20),
              padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
              semanticLabel: 'Shuffle random albums',
              enabled:
                  dashboard.hasGenres &&
                  dashboard.error == null &&
                  !dashboard.randomLoading,
              onTap: dashboard.hasGenres && dashboard.error == null
                  ? () => unawaited(dashboard.shuffle())
                  : null,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.canvas,
      body: DecoratedBox(
        decoration: homeBackground(colors, theme.brightness),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: l.outerHorizontal,
              vertical: l.outerVertical,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DashboardHeader(
                  serverName: jellyfin.serverName,
                  onOpenSettings: widget.onOpenSettings,
                ),
                SizedBox(height: l.gap),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: l.playerWidth,
                        child: _NowPlayingDeck(
                          playback: playback,
                          system: system,
                          library: library,
                          onOpenAlbum: currentAlbum == null
                              ? null
                              : () => unawaited(
                                  _openAlbumPage(
                                    context,
                                    dashboard,
                                    currentAlbum,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(width: l.gap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            tabsRow(),
                            SizedBox(height: l.dp(12)),
                            Expanded(
                              child: _tab == _JellyfinTab.favorites
                                  ? favoritesBody()
                                  : albumsBody(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openAlbum(
    BuildContext context,
    JellyfinDashboardController dashboard,
    JellyfinPlaybackController playback,
    JellyfinAlbum album, {
    bool shuffleAfter = false,
  }) {
    dashboard.markPlayed(album);
    final started = playback.playAlbum(album);
    if (shuffleAfter) {
      unawaited(
        started.then((error) async {
          if (error == null) await dashboard.shuffle();
        }),
      );
    } else {
      unawaited(started);
    }
    unawaited(_openAlbumPage(context, dashboard, album));
  }

  Future<void> _openAlbumPage(
    BuildContext context,
    JellyfinDashboardController dashboard,
    JellyfinAlbum album,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JellyfinAlbumScreen(album: album),
      ),
    );
    if (!context.mounted) return;
    await dashboard.loadFavorites();
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({this.serverName, this.onOpenSettings});

  final String? serverName;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final name = serverName?.trim();
    return SizedBox(
      height: l.headerHeight,
      child: Row(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Jellyfin',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(46),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1.04,
                    letterSpacing: l.sp(-1.1),
                    color: colors.ink,
                  ),
                ),
                SizedBox(width: l.dp(12)),
                Flexible(
                  child: Text(
                    name == null || name.isEmpty
                        ? 'Music library'
                        : 'Music library · $name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(18),
                      fontWeight: FontWeight.w500,
                      fontVariations: const [FontVariation('wght', 500)],
                      height: 1.15,
                      color: colors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const StatusRibbon(),
          if (onOpenSettings != null) ...[
            SizedBox(width: l.dp(10)),
            _SettingsButton(onTap: onOpenSettings!),
          ],
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final update = context.watch<UpdateController>();
    final showDot = update.updateAvailable;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Open settings',
      pressedScale: 0.96,
      child: SizedBox(
        height: l.ribbonHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: l.ribbonHeight,
              padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
              decoration: colors.raisedSurface(
                radius: l.dp(16),
                borderWidth: l.dp(1.25),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(
                    'assets/icons/settings.svg',
                    size: l.dp(28),
                    color: colors.accent,
                  ),
                  SizedBox(width: l.dp(10)),
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(26),
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                      height: 1,
                      letterSpacing: l.sp(-0.2),
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
            ),
            if (showDot)
              Positioned(
                right: l.dp(-2),
                top: l.dp(-2),
                child: Container(
                  key: const ValueKey('settings-update-dot'),
                  width: l.dp(16),
                  height: l.dp(16),
                  decoration: BoxDecoration(
                    color: colors.warning,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.surfaceStrong,
                      width: l.dp(2.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NowPlayingDeck extends StatefulWidget {
  const _NowPlayingDeck({
    required this.playback,
    required this.system,
    required this.library,
    required this.onOpenAlbum,
  });

  final JellyfinPlaybackController playback;
  final SystemController system;
  final JellyfinLibraryService library;
  final VoidCallback? onOpenAlbum;

  @override
  State<_NowPlayingDeck> createState() => _NowPlayingDeckState();
}

class _NowPlayingDeckState extends State<_NowPlayingDeck> {
  double? _seekDragMs;
  double? _volumeDrag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final playback = widget.playback;
    final system = widget.system;
    final library = widget.library;

    final currentAlbum = playback.currentAlbum;
    final active = playback.isActive || currentAlbum != null;
    final playing = playback.playing;
    final currentItem = playback.currentItem;
    final title = active
        ? (currentItem?.title ??
              playback.snapshot.title ??
              'Starting playback…')
        : 'Nothing playing';
    final artist = active
        ? (currentItem?.artist ??
              playback.snapshot.artist ??
              currentItem?.album)
        : null;
    final albumName = active
        ? (playback.nowPlayingAlbum ?? currentAlbum?.name)
        : null;
    final subtitleParts = <String>[
      if (artist != null && artist.trim().isNotEmpty) artist.trim(),
      if (albumName != null &&
          albumName.trim().isNotEmpty &&
          albumName.trim() != artist?.trim())
        albumName.trim(),
    ];
    final subtitle = subtitleParts.isEmpty
        ? 'Pick an album to start'
        : subtitleParts.join(' · ');

    final media = active ? playback.mediaPlayback : const MediaPlayback();
    final durationMs = media.durationMs > 0
        ? media.durationMs
        : (currentItem?.durationMs ?? 0);
    final rawPosition = (_seekDragMs ?? media.positionMs.toDouble()).clamp(
      0.0,
      durationMs > 0 ? durationMs.toDouble() : 1.0,
    );
    final position = Duration(milliseconds: rawPosition.round());
    final total = Duration(milliseconds: durationMs);
    final canSeek = active && durationMs > 0;
    final canOpenAlbum =
        active && currentAlbum != null && widget.onOpenAlbum != null;

    final imageUrl = currentAlbum == null
        ? null
        : library
              .imageUrl(currentAlbum.id, currentAlbum.imageTag, maxHeight: 600)
              ?.toString();
    final headers = library.imageHeaders;

    final volume = system.volume;
    final maxVolume = volume.max <= 0 ? 15 : volume.max;
    final minVolume = volume.min.clamp(0, maxVolume);
    final controlMax = maxVolume <= minVolume ? minVolume + 1 : maxVolume;
    final dragVolume = _volumeDrag;
    final effectiveIndex = (dragVolume ?? volume.index.toDouble()).clamp(
      0.0,
      controlMax.toDouble(),
    );
    final displayPercent = controlMax <= 0
        ? 0
        : ((effectiveIndex / controlMax) * 100).round();
    final percentLabel =
        '$displayPercent%${dragVolume == null && system.volumeUnconfirmed ? '?' : ''}';
    final volumeLocked = system.isVolumeFixed;

    Widget transport({
      required String asset,
      required String semanticLabel,
      required bool enabled,
      required bool primary,
      required VoidCallback onTap,
    }) {
      final size = l.dp(primary ? 76 : 56);
      final fg = primary ? colors.accentInk : colors.ink;
      final button = Container(
        width: size,
        height: size,
        decoration: primary
            ? BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(
                      Colors.white.withValues(
                        alpha: colors.isDark ? 0.12 : 0.1,
                      ),
                      colors.accent,
                    ),
                    colors.accent,
                  ],
                ),
                border: Border.all(color: colors.accent, width: l.dp(1.25)),
                boxShadow: [
                  BoxShadow(
                    color: colors.accent.withValues(
                      alpha: colors.isDark ? 0.2 : 0.16,
                    ),
                    blurRadius: l.dp(14),
                    spreadRadius: -2,
                    offset: Offset(0, l.dp(3)),
                  ),
                ],
              )
            : colors.raisedSurface(radius: size / 2, borderWidth: l.dp(1.25)),
        alignment: Alignment.center,
        child: playback.loading && primary
            ? SizedBox(
                width: l.dp(26),
                height: l.dp(26),
                child: CircularProgressIndicator(strokeWidth: 3, color: fg),
              )
            : AppIcon(asset, size: l.dp(primary ? 32 : 24), color: fg),
      );
      return Opacity(
        opacity: enabled ? 1 : 0.38,
        child: Pressable(
          onTap: enabled ? onTap : null,
          semanticLabel: semanticLabel,
          pressedScale: 0.93,
          child: button,
        ),
      );
    }

    Widget squareStep({
      required String iconAsset,
      required String semanticLabel,
      required VoidCallback? onTap,
    }) {
      final size = l.dp(52);
      return Opacity(
        opacity: onTap == null ? 0.38 : 1,
        child: Pressable(
          onTap: onTap,
          semanticLabel: semanticLabel,
          pressedScale: 0.94,
          child: Container(
            width: size,
            height: size,
            decoration: colors.raisedSurface(
              radius: l.dp(14),
              borderWidth: l.dp(1.25),
            ),
            alignment: Alignment.center,
            child: AppIcon(iconAsset, size: l.dp(22), color: colors.ink),
          ),
        ),
      );
    }

    return CockpitPanel(
      padding: EdgeInsets.all(l.dp(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = math.min(
                  math.min(constraints.maxWidth, constraints.maxHeight),
                  l.dp(232),
                );
                return Center(
                  child: SizedBox(
                    width: side,
                    height: side,
                    child: Pressable(
                      key: const ValueKey('jellyfin-now-playing-cover'),
                      onTap: canOpenAlbum ? widget.onOpenAlbum : null,
                      semanticLabel: canOpenAlbum
                          ? 'Open ${currentAlbum.name}'
                          : null,
                      pressedScale: 0.97,
                      borderRadius: BorderRadius.circular(l.dp(16)),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AlbumArtwork(
                            seed: currentAlbum?.id ?? 'idle',
                            imageUrl: imageUrl,
                            headers: headers,
                            radius: l.dp(16),
                            borderColor: active
                                ? colors.accent
                                : colors.borderStrong,
                            borderWidth: l.dp(active ? 1.5 : 1.25),
                            iconSize: l.dp(44),
                          ),
                          if (active)
                            Positioned(
                              left: l.dp(12),
                              top: l.dp(12),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: l.dp(12),
                                  vertical: l.dp(5),
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surface.withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: colors.accent.withValues(
                                      alpha: 0.55,
                                    ),
                                    width: l.dp(1.25),
                                  ),
                                ),
                                child: Text(
                                  playing ? 'Now playing' : 'Paused',
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: l.sp(16),
                                    fontWeight: FontWeight.w700,
                                    fontVariations: const [
                                      FontVariation('wght', 700),
                                    ],
                                    color: colors.ink,
                                  ),
                                ),
                              ),
                            ),
                          if (active && playing)
                            Positioned(
                              right: l.dp(12),
                              bottom: l.dp(12),
                              child: Container(
                                width: l.dp(40),
                                height: l.dp(40),
                                decoration: BoxDecoration(
                                  color: colors.accent,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: AppIcon(
                                  'assets/icons/volume-2.svg',
                                  size: l.dp(20),
                                  color: colors.accentInk,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: l.dp(12)),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(26),
              fontWeight: FontWeight.w700,
              fontVariations: const [FontVariation('wght', 700)],
              height: 1.1,
              letterSpacing: l.sp(-0.3),
              color: colors.ink,
            ),
          ),
          SizedBox(height: l.dp(2)),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(18),
              fontWeight: FontWeight.w500,
              fontVariations: const [FontVariation('wght', 500)],
              height: 1.2,
              color: colors.inkMuted,
            ),
          ),
          SizedBox(height: l.dp(6)),
          Row(
            children: [
              Text(
                formatDuration(position),
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(16),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: colors.inkMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: l.dp(8),
                    activeTrackColor: colors.accent,
                    inactiveTrackColor: colors.borderStrong,
                    thumbColor: colors.accent,
                    overlayColor: colors.accent.withValues(alpha: 0.14),
                    thumbShape: RoundSliderThumbShape(
                      enabledThumbRadius: l.dp(11),
                    ),
                    overlayShape: RoundSliderOverlayShape(
                      overlayRadius: l.dp(20),
                    ),
                  ),
                  child: Slider(
                    min: 0,
                    max: durationMs > 0 ? durationMs.toDouble() : 1,
                    value: durationMs > 0 ? rawPosition : 0,
                    onChanged: canSeek
                        ? (value) => setState(() => _seekDragMs = value)
                        : null,
                    onChangeEnd: canSeek
                        ? (value) {
                            setState(() => _seekDragMs = null);
                            unawaited(
                              playback.seek(
                                Duration(milliseconds: value.round()),
                              ),
                            );
                          }
                        : null,
                  ),
                ),
              ),
              Text(
                formatDuration(total),
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(16),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: colors.inkMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(height: l.dp(2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              transport(
                asset: 'assets/icons/skip-back.svg',
                semanticLabel: 'Previous track',
                enabled: active && playback.canGoPrevious && !playback.loading,
                primary: false,
                onTap: () => unawaited(playback.previous()),
              ),
              SizedBox(width: l.dp(18)),
              transport(
                asset: playing
                    ? 'assets/icons/pause.svg'
                    : 'assets/icons/play.svg',
                semanticLabel: playing ? 'Pause music' : 'Play music',
                enabled: active && !playback.loading,
                primary: true,
                onTap: () => unawaited(playback.toggle()),
              ),
              SizedBox(width: l.dp(18)),
              transport(
                asset: 'assets/icons/skip-forward.svg',
                semanticLabel: 'Next track',
                enabled: active && playback.canGoNext && !playback.loading,
                primary: false,
                onTap: () => unawaited(playback.next()),
              ),
            ],
          ),
          SizedBox(height: l.dp(12)),
          Row(
            children: [
              Text(
                'Volume',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(17),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  color: colors.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                percentLabel,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(22),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: colors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(height: l.dp(4)),
          Row(
            children: [
              squareStep(
                iconAsset: 'assets/icons/minus.svg',
                semanticLabel: 'Volume down',
                onTap: volumeLocked
                    ? null
                    : () => unawaited(system.adjustVolume(-1)),
              ),
              SizedBox(width: l.dp(8)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: l.dp(8),
                    activeTrackColor: colors.accent,
                    inactiveTrackColor: colors.borderStrong,
                    thumbColor: colors.accent,
                    overlayColor: colors.accent.withValues(alpha: 0.14),
                    thumbShape: RoundSliderThumbShape(
                      enabledThumbRadius: l.dp(10),
                    ),
                    overlayShape: RoundSliderOverlayShape(
                      overlayRadius: l.dp(18),
                    ),
                  ),
                  child: Slider(
                    min: 0,
                    max: controlMax.toDouble(),
                    value: effectiveIndex,
                    onChanged: volumeLocked
                        ? null
                        : (value) => setState(() => _volumeDrag = value),
                    onChangeEnd: volumeLocked
                        ? null
                        : (value) {
                            setState(() => _volumeDrag = null);
                            unawaited(system.setVolume(value.round()));
                          },
                  ),
                ),
              ),
              SizedBox(width: l.dp(8)),
              squareStep(
                iconAsset: 'assets/icons/plus.svg',
                semanticLabel: 'Volume up',
                onTap: volumeLocked
                    ? null
                    : () => unawaited(system.adjustVolume(1)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlbumSection extends StatelessWidget {
  const _AlbumSection({
    required this.title,
    required this.albums,
    required this.emptyText,
    required this.imageFor,
    required this.headers,
    required this.currentAlbumId,
    required this.currentPlaying,
    required this.onPlay,
    this.error,
  });

  final String title;
  final List<JellyfinAlbum> albums;
  final String emptyText;
  final String? Function(JellyfinAlbum album) imageFor;
  final Map<String, String> headers;
  final String? currentAlbumId;
  final bool currentPlaying;
  final ValueChanged<JellyfinAlbum> onPlay;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: l.sp(26),
            fontWeight: FontWeight.w700,
            fontVariations: const [FontVariation('wght', 700)],
            height: 1.1,
            letterSpacing: l.sp(-0.3),
            color: colors.ink,
          ),
        ),
        SizedBox(height: l.dp(8)),
        if (error != null)
          SizedBox(
            height: l.dp(96),
            child: Center(
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(18),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  color: colors.danger,
                ),
              ),
            ),
          )
        else if (albums.isEmpty)
          SizedBox(
            height: l.dp(96),
            child: Center(
              child: Text(
                emptyText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(18),
                  fontWeight: FontWeight.w500,
                  fontVariations: const [FontVariation('wght', 500)],
                  color: colors.inkMuted,
                ),
              ),
            ),
          )
        else
          _AlbumRow(
            key: ValueKey('album-row-$title'),
            albums: albums,
            imageFor: imageFor,
            headers: headers,
            currentAlbumId: currentAlbumId,
            currentPlaying: currentPlaying,
            onPlay: onPlay,
          ),
      ],
    );
  }
}

class _AlbumRow extends StatelessWidget {
  const _AlbumRow({
    super.key,
    required this.albums,
    required this.imageFor,
    required this.headers,
    required this.currentAlbumId,
    required this.currentPlaying,
    required this.onPlay,
  });

  final List<JellyfinAlbum> albums;
  final String? Function(JellyfinAlbum album) imageFor;
  final Map<String, String> headers;
  final String? currentAlbumId;
  final bool currentPlaying;
  final ValueChanged<JellyfinAlbum> onPlay;

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = l.dp(12);
        final itemWidth = math.max(0.0, (constraints.maxWidth - gap * 2) / 3);
        final itemHeight = itemWidth + l.dp(64);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < albums.length; index++) ...[
                if (index > 0) SizedBox(width: gap),
                SizedBox(
                  width: itemWidth,
                  height: itemHeight,
                  child: _AlbumCard(
                    album: albums[index],
                    imageUrl: imageFor(albums[index]),
                    headers: headers,
                    isCurrent: currentAlbumId == albums[index].id,
                    isPlaying:
                        currentPlaying && currentAlbumId == albums[index].id,
                    onTap: () => onPlay(albums[index]),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AlbumGrid extends StatelessWidget {
  const _AlbumGrid({
    required this.albums,
    required this.imageFor,
    required this.headers,
    required this.currentAlbumId,
    required this.currentPlaying,
    required this.onPlay,
  });

  final List<JellyfinAlbum> albums;
  final String? Function(JellyfinAlbum album) imageFor;
  final Map<String, String> headers;
  final String? currentAlbumId;
  final bool currentPlaying;
  final ValueChanged<JellyfinAlbum> onPlay;

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = l.dp(12);
        final cover = math.max(0.0, (constraints.maxWidth - gap * 2) / 3);
        final itemHeight = cover + l.dp(64);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            mainAxisExtent: itemHeight,
          ),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            final album = albums[index];
            return _AlbumCard(
              album: album,
              imageUrl: imageFor(album),
              headers: headers,
              isCurrent: currentAlbumId == album.id,
              isPlaying: currentPlaying && currentAlbumId == album.id,
              onTap: () => onPlay(album),
            );
          },
        );
      },
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.album,
    required this.imageUrl,
    required this.headers,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
  });

  final JellyfinAlbum album;
  final String? imageUrl;
  final Map<String, String> headers;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Open ${album.name}',
      pressedScale: 0.97,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AlbumArtwork(
                  seed: album.id,
                  imageUrl: imageUrl,
                  headers: headers,
                  radius: l.dp(16),
                  borderColor: isCurrent ? colors.accent : colors.border,
                  borderWidth: l.dp(isCurrent ? 1.5 : 1.25),
                  iconSize: l.dp(36),
                ),
                if (isCurrent)
                  Positioned(
                    right: l.dp(10),
                    bottom: l.dp(10),
                    child: Container(
                      width: l.dp(38),
                      height: l.dp(38),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.surface,
                          width: l.dp(1.25),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: isPlaying
                          ? MiniEqualizer(
                              size: l.dp(18),
                              color: colors.accentInk,
                            )
                          : AppIcon(
                              'assets/icons/play.svg',
                              size: l.dp(17),
                              color: colors.accentInk,
                            ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: l.dp(6)),
          Text(
            album.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(20),
              fontWeight: FontWeight.w700,
              fontVariations: const [FontVariation('wght', 700)],
              height: 1.15,
              color: colors.ink,
            ),
          ),
          SizedBox(height: l.dp(2)),
          Text(
            album.artist.isEmpty ? 'Unknown artist' : album.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(16),
              fontWeight: FontWeight.w500,
              fontVariations: const [FontVariation('wght', 500)],
              height: 1.2,
              color: colors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(18),
              fontWeight: FontWeight.w500,
              fontVariations: const [FontVariation('wght', 500)],
              color: colors.inkMuted,
            ),
          ),
          SizedBox(height: l.dp(12)),
          CockpitButton(
            label: 'Retry',
            variant: CockpitButtonVariant.raised,
            height: l.dp(54),
            fontSize: l.sp(20),
            padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}
