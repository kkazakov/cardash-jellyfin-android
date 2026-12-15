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
import '../../core/widgets/subpage_shell.dart';
import '../../data/models/jellyfin_library.dart';
import '../../data/models/media_playback.dart';
import '../../data/services/jellyfin_library_service.dart';
import '../home/system_controller.dart';
import 'duration_format.dart';
import 'jellyfin_playback_controller.dart';

class JellyfinAlbumScreen extends StatefulWidget {
  const JellyfinAlbumScreen({super.key, required this.album});

  final JellyfinAlbum album;

  @override
  State<JellyfinAlbumScreen> createState() => _JellyfinAlbumScreenState();
}

class _JellyfinAlbumScreenState extends State<JellyfinAlbumScreen> {
  late final JellyfinLibraryService _library;
  late Future<List<JellyfinTrack>> _tracksFuture;
  late bool _isFavorite;
  bool _favoriteBusy = false;
  double? _seekDragMs;
  int? _trackCount;
  Duration? _totalDuration;

  @override
  void initState() {
    super.initState();
    _library = context.read<JellyfinLibraryService>();
    _tracksFuture = _loadTracks();
    _isFavorite = widget.album.isFavorite;
    unawaited(_loadFavorite());
  }

  Future<List<JellyfinTrack>> _loadTracks() {
    final future = _library.albumTracks(widget.album.id);
    unawaited(
      future.then((tracks) {
        if (!mounted) return;
        var total = Duration.zero;
        for (final track in tracks) {
          total += track.duration;
        }
        setState(() {
          _trackCount = tracks.length;
          _totalDuration = total;
        });
      }, onError: (_) {}),
    );
    return future;
  }

  void _reloadTracks() {
    setState(() {
      _trackCount = null;
      _totalDuration = null;
      _tracksFuture = _loadTracks();
    });
  }

  Future<void> _loadFavorite() async {
    try {
      final favorite = await _library.isFavorite(widget.album.id);
      if (!mounted) return;
      setState(() => _isFavorite = favorite);
    } catch (_) {
      // Keep the album's incoming state if the lookup fails.
    }
  }

  Future<void> _toggleFavorite() async {
    if (_favoriteBusy) return;
    final next = !_isFavorite;
    setState(() => _favoriteBusy = true);
    try {
      await _library.setFavorite(widget.album.id, next);
      if (!mounted) return;
      setState(() {
        _isFavorite = next;
        _favoriteBusy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _favoriteBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update favorites.')),
      );
    }
  }

  String _albumTitle(JellyfinAlbum album) {
    final year = album.year;
    if (year == null || year <= 0 || album.name.contains('($year)')) {
      return album.name;
    }
    return '${album.name} ($year)';
  }

  String _albumSubtitle(JellyfinAlbum album) {
    final artist = album.artist.isEmpty ? 'Unknown artist' : album.artist;
    final count = _trackCount;
    if (count == null) return artist;
    return '$artist · $count ${count == 1 ? 'track' : 'tracks'}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final playback = context.watch<JellyfinPlaybackController>();
    final system = context.watch<SystemController>();

    final active = playback.isCurrentAlbum(widget.album);
    final playing = active && playback.playing;
    final currentItem = active ? playback.currentItem : null;
    final currentTitle = active
        ? (currentItem?.title ?? playback.snapshot.title ?? widget.album.name)
        : playback.loading
        ? 'Starting playback…'
        : widget.album.name;
    final currentArtist = active
        ? (currentItem?.artist ??
              playback.snapshot.artist ??
              widget.album.artist)
        : widget.album.artist;
    final currentTrackId = active
        ? (currentItem?.trackId ?? playback.snapshot.itemId)
        : null;
    final queueLength = playback.queueItems.length;
    final queueIndex = active ? playback.snapshot.index : -1;
    final trackLabel = active && queueIndex >= 0 && queueIndex < queueLength
        ? 'Track ${queueIndex + 1} of $queueLength'
        : active
        ? (playing ? 'Now playing' : 'Paused')
        : playback.loading
        ? 'Starting…'
        : 'Ready';
    final media = active
        ? playback.mediaPlayback
        : MediaPlayback(
            hasAccess: true,
            title: widget.album.name,
            artist: widget.album.artist,
          );
    final imageUrl = _library
        .imageUrl(widget.album.id, widget.album.imageTag, maxHeight: 600)
        ?.toString();
    final headers = _library.imageHeaders;

    final error = playback.error;
    final durationMs = media.durationMs > 0
        ? media.durationMs
        : (playback.currentItem?.durationMs ?? 0);
    final total = Duration(milliseconds: durationMs);
    final rawPosition = (_seekDragMs ?? media.positionMs.toDouble()).clamp(
      0.0,
      durationMs > 0 ? durationMs.toDouble() : 1.0,
    );
    final position = Duration(milliseconds: rawPosition.round());
    final canSeek = active && durationMs > 0;
    final canToggle = !playback.loading;

    Widget playerPanel() {
      return SizedBox(
        key: const ValueKey('jellyfin-album-progress-card'),
        child: CockpitPanel(
          padding: EdgeInsets.all(l.dp(24)),
          radius: 30,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = math.min(
                      math.min(constraints.maxWidth, constraints.maxHeight),
                      l.dp(276),
                    );
                    return Center(
                      child: SizedBox(
                        key: const ValueKey('jellyfin-album-cover'),
                        width: side,
                        height: side,
                        child: AlbumArtwork(
                          seed: widget.album.id,
                          imageUrl: imageUrl,
                          headers: headers,
                          radius: l.dp(28),
                          borderColor: colors.borderStrong,
                          borderWidth: l.dp(2.5),
                          iconSize: l.dp(64),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: l.dp(14)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      currentTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(40),
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        height: 1.08,
                        letterSpacing: l.sp(-0.8),
                        color: colors.ink,
                      ),
                    ),
                  ),
                  SizedBox(width: l.dp(12)),
                  Text(
                    trackLabel,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(21),
                      fontWeight: FontWeight.w600,
                      fontVariations: const [FontVariation('wght', 600)],
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ),
              SizedBox(height: l.dp(2)),
              Text(
                currentArtist.isEmpty ? 'Unknown artist' : currentArtist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(24),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  height: 1.2,
                  color: colors.inkMuted,
                ),
              ),
              if (error != null) ...[
                SizedBox(height: l.dp(8)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        error,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(18),
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                          color: colors.danger,
                        ),
                      ),
                    ),
                    SizedBox(width: l.dp(8)),
                    CockpitButton(
                      label: 'Retry',
                      variant: CockpitButtonVariant.raised,
                      height: l.dp(52),
                      fontSize: l.sp(20),
                      padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                      onTap: () {
                        unawaited(playback.playAlbum(widget.album));
                      },
                    ),
                  ],
                ),
              ],
              SizedBox(height: l.dp(10)),
              Row(
                children: [
                  Text(
                    formatDuration(position),
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(20),
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                      color: colors.inkMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: l.dp(13),
                        activeTrackColor: colors.accent,
                        inactiveTrackColor: colors.border,
                        thumbColor: colors.accent,
                        overlayColor: colors.accent.withValues(alpha: 0.14),
                        thumbShape: RoundSliderThumbShape(
                          enabledThumbRadius: l.dp(16),
                        ),
                        overlayShape: RoundSliderOverlayShape(
                          overlayRadius: l.dp(24),
                        ),
                      ),
                      child: Slider(
                        min: 0,
                        max: durationMs > 0 ? durationMs.toDouble() : 1,
                        value: durationMs > 0 ? rawPosition : 0,
                        onChanged: canSeek
                            ? (value) {
                                setState(() => _seekDragMs = value);
                              }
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
                      fontSize: l.sp(20),
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                      color: colors.inkMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              SizedBox(height: l.dp(8)),
              SizedBox(
                height: l.dp(106),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _AlbumTransportButton(
                          asset: 'assets/icons/skip-back.svg',
                          semanticLabel: 'Previous track',
                          size: l.dp(78),
                          iconSize: l.dp(32),
                          enabled: active && playback.canGoPrevious,
                          onTap: () => unawaited(playback.previous()),
                        ),
                        SizedBox(width: l.dp(16)),
                        _AlbumTransportButton(
                          asset: playing
                              ? 'assets/icons/pause.svg'
                              : 'assets/icons/play.svg',
                          semanticLabel: playing ? 'Pause music' : 'Play music',
                          primary: true,
                          size: l.dp(106),
                          iconSize: l.dp(44),
                          enabled: canToggle,
                          onTap: () {
                            if (playback.loading) return;
                            if (active) {
                              unawaited(playback.toggle());
                            } else {
                              unawaited(playback.playAlbum(widget.album));
                            }
                          },
                        ),
                        SizedBox(width: l.dp(16)),
                        _AlbumTransportButton(
                          asset: 'assets/icons/skip-forward.svg',
                          semanticLabel: 'Next track',
                          size: l.dp(78),
                          iconSize: l.dp(32),
                          enabled: active && playback.canGoNext,
                          onTap: () => unawaited(playback.next()),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _FavoriteButton(
                        size: l.dp(76),
                        isFavorite: _isFavorite,
                        busy: _favoriteBusy,
                        onTap: _toggleFavorite,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: l.dp(12)),
              _AlbumVolumeControls(system: system),
            ],
          ),
        ),
      );
    }

    Widget trackListPanel() {
      String summary;
      final count = _trackCount;
      final duration = _totalDuration;
      if (count == null) {
        summary = '';
      } else {
        final minutes = math.max(0, (duration?.inSeconds ?? 0) / 60).round();
        summary = '$count ${count == 1 ? 'track' : 'tracks'} · $minutes min';
      }
      return CockpitPanel(
        padding: EdgeInsets.all(l.dp(20)),
        radius: 30,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Tracks',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(30),
                    fontWeight: FontWeight.w800,
                    fontVariations: const [FontVariation('wght', 800)],
                    height: 1.1,
                    color: colors.ink,
                  ),
                ),
                const Spacer(),
                if (summary.isNotEmpty)
                  Text(
                    summary,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(21),
                      fontWeight: FontWeight.w600,
                      fontVariations: const [FontVariation('wght', 600)],
                      color: colors.inkMuted,
                    ),
                  ),
              ],
            ),
            SizedBox(height: l.dp(10)),
            Expanded(
              child: FutureBuilder<List<JellyfinTrack>>(
                future: _tracksFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Could not load tracks.',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(22),
                              fontWeight: FontWeight.w600,
                              fontVariations: const [
                                FontVariation('wght', 600),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                          SizedBox(height: l.dp(12)),
                          CockpitButton(
                            label: 'Retry',
                            variant: CockpitButtonVariant.raised,
                            height: l.dp(64),
                            fontSize: l.sp(23),
                            onTap: _reloadTracks,
                          ),
                        ],
                      ),
                    );
                  }
                  final tracks = snapshot.data ?? const <JellyfinTrack>[];
                  if (tracks.isEmpty) {
                    return Center(
                      child: Text(
                        'No tracks in this album.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(22),
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                          color: colors.inkMuted,
                        ),
                      ),
                    );
                  }
                  return SizedBox.expand(
                    key: const ValueKey('jellyfin-album-track-list'),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: tracks.length,
                      separatorBuilder: (_, _) => Divider(
                        color: colors.border.withValues(alpha: 0.7),
                        height: l.dp(2),
                        thickness: l.dp(1.5),
                      ),
                      itemBuilder: (context, index) {
                        final track = tracks[index];
                        return _TrackRow(
                          track: track,
                          isCurrent: track.id == currentTrackId,
                          isPlaying: playing,
                          onTap: () => _playTrack(tracks, index),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    return SubpageShell(
      title: _albumTitle(widget.album),
      subtitle: _albumSubtitle(widget.album),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: l.dp(520), child: playerPanel()),
          SizedBox(width: l.dp(16)),
          Expanded(child: trackListPanel()),
        ],
      ),
    );
  }

  Future<void> _playTrack(List<JellyfinTrack> tracks, int index) async {
    final playback = context.read<JellyfinPlaybackController>();
    if (playback.loading) {
      await playback.playTrackAt(index);
      return;
    }
    if (!playback.isCurrentAlbum(widget.album)) {
      final error = await playback.playAlbum(widget.album);
      if (error != null) return;
    }
    await playback.playTrackAt(index);
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.size,
    required this.isFavorite,
    required this.busy,
    required this.onTap,
  });

  final double size;
  final bool isFavorite;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: busy ? null : onTap,
      semanticLabel: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      pressedScale: 0.94,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isFavorite ? colors.accentSoft : colors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: isFavorite ? colors.accent : colors.borderStrong,
            width: l.dp(2.5),
          ),
        ),
        alignment: Alignment.center,
        child: busy
            ? SizedBox(
                width: size * 0.36,
                height: size * 0.36,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.accent,
                ),
              )
            : AppIcon(
                isFavorite
                    ? 'assets/icons/heart-filled.svg'
                    : 'assets/icons/heart.svg',
                size: size * 0.5,
                color: isFavorite ? colors.accent : colors.inkMuted,
              ),
      ),
    );
  }
}

class _AlbumTransportButton extends StatelessWidget {
  const _AlbumTransportButton({
    required this.asset,
    required this.semanticLabel,
    required this.size,
    required this.iconSize,
    required this.onTap,
    this.enabled = true,
    this.primary = false,
  });

  final String asset;
  final String semanticLabel;
  final double size;
  final double iconSize;
  final VoidCallback onTap;
  final bool enabled;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Pressable(
        onTap: enabled ? onTap : null,
        semanticLabel: semanticLabel,
        pressedScale: 0.93,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: primary ? colors.accent : colors.surfaceStrong,
            shape: BoxShape.circle,
            border: Border.all(
              color: primary ? colors.accent : colors.borderStrong,
              width: l.dp(2),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: isDark ? 0.3 : 0.08),
                blurRadius: l.dp(12),
                offset: Offset(0, l.dp(4)),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AppIcon(
            asset,
            size: iconSize,
            color: primary ? colors.accentInk : colors.ink,
          ),
        ),
      ),
    );
  }
}

class _AlbumVolumeControls extends StatelessWidget {
  const _AlbumVolumeControls({required this.system});

  final SystemController system;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final enabled = !system.isVolumeFixed;
    final muted = system.isMuted;
    return Row(
      children: [
        _AlbumVolumeStep(
          iconAsset: 'assets/icons/minus.svg',
          semanticLabel: 'Volume down',
          width: l.dp(70),
          height: l.dp(68),
          onTap: enabled ? () => unawaited(system.adjustVolume(-1)) : null,
        ),
        SizedBox(width: l.dp(10)),
        Expanded(
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: Pressable(
              onTap: enabled ? () => unawaited(system.toggleMute()) : null,
              semanticLabel: muted ? 'Unmute' : 'Mute',
              pressedScale: 0.97,
              child: Container(
                height: l.dp(68),
                decoration: BoxDecoration(
                  color: muted ? colors.accentSoft : colors.surfaceStrong,
                  borderRadius: BorderRadius.circular(l.dp(22)),
                  border: Border.all(
                    color: muted ? colors.accent : colors.borderStrong,
                    width: l.dp(2),
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppIcon(
                      muted
                          ? 'assets/icons/volume-x.svg'
                          : 'assets/icons/volume-2.svg',
                      size: l.dp(28),
                      color: muted ? colors.accent : colors.inkMuted,
                    ),
                    SizedBox(width: l.dp(10)),
                    Text(
                      muted ? 'Unmute' : 'Mute',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(24),
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        color: colors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: l.dp(10)),
        _AlbumVolumeStep(
          iconAsset: 'assets/icons/plus.svg',
          semanticLabel: 'Volume up',
          width: l.dp(70),
          height: l.dp(68),
          onTap: enabled ? () => unawaited(system.adjustVolume(1)) : null,
        ),
      ],
    );
  }
}

class _AlbumVolumeStep extends StatelessWidget {
  const _AlbumVolumeStep({
    required this.iconAsset,
    required this.semanticLabel,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final String iconAsset;
  final String semanticLabel;
  final double width;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Pressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        pressedScale: 0.94,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: colors.surfaceStrong,
            borderRadius: BorderRadius.circular(l.dp(20)),
            border: Border.all(color: colors.borderStrong, width: l.dp(2)),
          ),
          alignment: Alignment.center,
          child: AppIcon(
            iconAsset,
            size: l.dp(28),
            color: onTap == null ? colors.inkDim : colors.ink,
          ),
        ),
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.track,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
  });

  final JellyfinTrack track;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Play ${track.name}',
      pressedScale: 0.985,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: l.dp(96)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: l.dp(16),
            vertical: l.dp(10),
          ),
          decoration: BoxDecoration(
            color: isCurrent ? colors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(l.dp(19)),
            border: Border.all(
              color: isCurrent ? colors.accent : Colors.transparent,
              width: l.dp(2.5),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: l.dp(44),
                child: Text(
                  track.displayIndex,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(22),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    color: isCurrent ? colors.accent : colors.inkDim,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(width: l.dp(8)),
              Expanded(
                child: Text(
                  track.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(28),
                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                    fontVariations: [
                      FontVariation('wght', isCurrent ? 800 : 600),
                    ],
                    height: 1.15,
                    color: isCurrent ? colors.accent : colors.ink,
                  ),
                ),
              ),
              if (isCurrent) ...[
                SizedBox(width: l.dp(10)),
                isPlaying
                    ? MiniEqualizer(size: l.dp(20), color: colors.accent)
                    : AppIcon(
                        'assets/icons/play.svg',
                        size: l.dp(18),
                        color: colors.accent,
                      ),
              ],
              SizedBox(width: l.dp(12)),
              Text(
                formatDuration(track.duration),
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(22),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: isCurrent ? colors.accent : colors.inkMuted,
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
