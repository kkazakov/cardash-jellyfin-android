import 'package:cardash_jellyfin/core/theme/app_theme.dart';
import 'package:cardash_jellyfin/data/models/jellyfin_library.dart';
import 'package:cardash_jellyfin/data/services/jellyfin_library_service.dart';
import 'package:cardash_jellyfin/features/home/system_controller.dart';
import 'package:cardash_jellyfin/features/jellyfin/jellyfin_album_screen.dart';
import 'package:cardash_jellyfin/features/jellyfin/jellyfin_playback_controller.dart';
import 'package:cardash_jellyfin/features/settings/jellyfin_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'jellyfin_fakes.dart';

Future<_AlbumHarness> _harness() async {
  final jellyfin = await configuredJellyfinController();
  final gateway = FakeJellyfinLibraryGateway()
    ..albumFavorite = true
    ..tracks = {
      'album-1': [
        track('t1', albumId: 'album-1', albumName: 'Album 1', index: 1),
        track('t2', albumId: 'album-1', albumName: 'Album 1', index: 2),
        track('t3', albumId: 'album-1', albumName: 'Album 1', index: 3),
      ],
    };
  final library = JellyfinLibraryService(
    connectionProvider: () => jellyfin.connection,
    gateway: gateway,
  );
  final platform = FakeJellyfinPlaybackPlatform();
  final playback = JellyfinPlaybackController(
    platform,
    library,
    jellyfin,
    pollInterval: const Duration(hours: 1),
  );
  final albumOne = album('album-1', year: 2025);
  await playback.playAlbum(albumOne);
  final system = SystemController(FakeSystemPlatform());
  return _AlbumHarness(
    jellyfin: jellyfin,
    gateway: gateway,
    library: library,
    platform: platform,
    playback: playback,
    system: system,
    album: albumOne,
  );
}

class _AlbumHarness {
  _AlbumHarness({
    required this.jellyfin,
    required this.gateway,
    required this.library,
    required this.platform,
    required this.playback,
    required this.system,
    required this.album,
  });

  final JellyfinController jellyfin;
  final FakeJellyfinLibraryGateway gateway;
  final JellyfinLibraryService library;
  final FakeJellyfinPlaybackPlatform platform;
  final JellyfinPlaybackController playback;
  final SystemController system;
  final JellyfinAlbum album;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    playback.dispose();
    jellyfin.dispose();
    system.dispose();
  }

  Widget wrap({bool dark = false}) {
    return MultiProvider(
      providers: [
        Provider<JellyfinLibraryService>.value(value: library),
        ChangeNotifierProvider<JellyfinController>.value(value: jellyfin),
        ChangeNotifierProvider<JellyfinPlaybackController>.value(
          value: playback,
        ),
        ChangeNotifierProvider<SystemController>.value(value: system),
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: JellyfinAlbumScreen(album: album),
      ),
    );
  }
}

void main() {
  testWidgets('shows split player/tracklist and changes tracks', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final harness = await _harness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrap());
    await tester.pumpAndSettle();

    expect(find.text('Album album-1 (2025)'), findsOneWidget);
    expect(find.text('Artist album-1 · 3 tracks'), findsOneWidget);
    expect(find.text('Tracks'), findsOneWidget);
    expect(find.text('3 tracks · 9 min'), findsOneWidget);
    expect(find.text('Track t1'), findsWidgets);
    expect(find.text('Track t2'), findsOneWidget);
    expect(find.text('Track t3'), findsOneWidget);
    expect(find.text('Track 1 of 3'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.bySemanticsLabel('Previous track'), findsOneWidget);
    expect(find.bySemanticsLabel('Pause music'), findsOneWidget);
    expect(find.bySemanticsLabel('Next track'), findsOneWidget);
    expect(find.bySemanticsLabel('Volume down'), findsOneWidget);
    expect(find.bySemanticsLabel('Unmute'), findsOneWidget);
    expect(find.bySemanticsLabel('Volume up'), findsOneWidget);
    expect(find.bySemanticsLabel('Remove from favorites'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    expect(find.byKey(const ValueKey('status-ribbon')), findsOneWidget);

    final playerRect = tester.getRect(
      find.byKey(const ValueKey('jellyfin-album-progress-card')),
    );
    final coverRect = tester.getRect(
      find.byKey(const ValueKey('jellyfin-album-cover')),
    );
    final trackListRect = tester.getRect(
      find.byKey(const ValueKey('jellyfin-album-track-list')),
    );
    expect(playerRect.contains(coverRect.center), isTrue);
    expect(playerRect.right, lessThan(trackListRect.left));
    expect(trackListRect.top, greaterThan(playerRect.top));
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(Slider), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(
      harness.platform.commands.any((command) => command.startsWith('seek:')),
      isTrue,
    );

    await tester.tap(find.bySemanticsLabel('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(harness.gateway.setFavoriteCalls, 1);
    expect(harness.gateway.lastFavoriteValue, isFalse);
    expect(find.bySemanticsLabel('Add to favorites'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Next track'));
    await tester.pumpAndSettle();
    expect(harness.platform.commands, contains('next'));
    expect(harness.playback.currentItem?.trackId, 't2');
    expect(find.text('Track t2'), findsWidgets);
    expect(find.text('Track 2 of 3'), findsOneWidget);

    await tester.tap(find.text('Track t3'));
    await tester.pumpAndSettle();
    expect(harness.platform.commands, contains('seekToIndex:2'));
    expect(harness.playback.currentItem?.trackId, 't3');

    await tester.tap(find.bySemanticsLabel('Previous track'));
    await tester.pumpAndSettle();
    expect(harness.platform.commands, contains('previous'));
    expect(harness.playback.currentItem?.trackId, 't2');

    await tester.tap(find.bySemanticsLabel('Unmute'));
    await tester.pumpAndSettle();
    expect(harness.system.isMuted, isFalse);
    expect(find.bySemanticsLabel('Mute'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mute'));
    await tester.pumpAndSettle();
    expect(harness.system.isMuted, isTrue);
    expect(find.bySemanticsLabel('Unmute'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1024, 600));
    await tester.pumpAndSettle();
    final narrowPlayer = tester.getRect(
      find.byKey(const ValueKey('jellyfin-album-progress-card')),
    );
    final narrowList = tester.getRect(
      find.byKey(const ValueKey('jellyfin-album-track-list')),
    );
    expect(narrowPlayer.right, lessThan(narrowList.left));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    harness.dispose();
  });

  testWidgets('album screen fits all viewports in both themes', (tester) async {
    const sizes = [Size(1280, 800), Size(1280, 720), Size(1024, 600)];
    for (final size in sizes) {
      for (final dark in const [false, true]) {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final harness = await _harness();
        await tester.pumpWidget(harness.wrap(dark: dark));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'album overflow at $size dark=$dark',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        harness.dispose();
      }
    }
  });
}
