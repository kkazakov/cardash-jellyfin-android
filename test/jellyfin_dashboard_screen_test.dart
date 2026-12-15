import 'package:cardash_jellyfin/core/theme/app_theme.dart';
import 'package:cardash_jellyfin/data/models/jellyfin_library.dart';
import 'package:cardash_jellyfin/data/models/jellyfin_models.dart';
import 'package:cardash_jellyfin/data/models/update_info.dart';
import 'package:cardash_jellyfin/data/services/jellyfin_library_service.dart';
import 'package:cardash_jellyfin/data/services/update_service.dart';
import 'package:cardash_jellyfin/features/home/system_controller.dart';
import 'package:cardash_jellyfin/features/jellyfin/jellyfin_dashboard_screen.dart';
import 'package:cardash_jellyfin/features/jellyfin/jellyfin_playback_controller.dart';
import 'package:cardash_jellyfin/features/settings/jellyfin_controller.dart';
import 'package:cardash_jellyfin/features/settings/update_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'jellyfin_fakes.dart';

class _Fixture {
  _Fixture({
    required this.jellyfin,
    required this.gateway,
    required this.library,
    required this.playback,
  });

  final JellyfinController jellyfin;
  final FakeJellyfinLibraryGateway gateway;
  final JellyfinLibraryService library;
  final JellyfinPlaybackController playback;
}

Future<_Fixture> _fixture({List<String> genres = const ['metal']}) async {
  final jellyfin = await configuredJellyfinController();
  await jellyfin.setGenreSelections([
    for (final id in genres) JellyfinGenreSelection(id: id, label: id),
  ]);
  final gateway = FakeJellyfinLibraryGateway()
    ..played = [
      track('a2', albumId: 'album-a', albumName: 'Album A'),
      track('a1', albumId: 'album-a', albumName: 'Album A'),
      track('b1', albumId: 'album-b', albumName: 'Album B'),
      track('c1', albumId: 'album-c', albumName: 'Album C'),
      track('d1', albumId: 'album-d', albumName: 'Album D'),
      track('e1', albumId: 'album-e', albumName: 'Album E'),
      track('f1', albumId: 'album-f', albumName: 'Album F'),
    ]
    ..added = [
      album('new-1'),
      album('new-2'),
      album('new-3'),
      album('new-4'),
      album('new-5'),
      album('new-6'),
    ]
    ..random = [
      album('r1'),
      album('r2'),
      album('r3'),
      album('r4'),
      album('r5'),
      album('r6'),
    ]
    ..genres = const ['Metal', 'Jazz'];
  final library = testLibraryService(jellyfin, gateway);
  final playback = JellyfinPlaybackController(
    FakeJellyfinPlaybackPlatform(),
    library,
    jellyfin,
    pollInterval: const Duration(hours: 1),
  );
  return _Fixture(
    jellyfin: jellyfin,
    gateway: gateway,
    library: library,
    playback: playback,
  );
}

Future<void> _pump(
  WidgetTester tester,
  _Fixture fixture, {
  JellyfinAlbum? openAlbum,
  Size size = const Size(1280, 800),
  bool dark = false,
  VoidCallback? onOpenSettings,
  UpdateController? update,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  addTearDown(fixture.playback.dispose);
  addTearDown(fixture.jellyfin.dispose);
  final system = SystemController(FakeSystemPlatform());
  addTearDown(system.dispose);
  final updates = update ?? UpdateController(FakeSystemPlatform());
  addTearDown(updates.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<JellyfinLibraryService>.value(value: fixture.library),
        ChangeNotifierProvider<JellyfinController>.value(
          value: fixture.jellyfin,
        ),
        ChangeNotifierProvider<JellyfinPlaybackController>.value(
          value: fixture.playback,
        ),
        ChangeNotifierProvider<SystemController>.value(value: system),
        ChangeNotifierProvider<UpdateController>.value(value: updates),
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: JellyfinDashboardScreen(
          openAlbum: openAlbum,
          onOpenSettings: onOpenSettings,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _AvailableUpdateService extends UpdateService {
  @override
  Future<UpdateInfo> check(String currentVersion) async {
    return UpdateInfo(
      currentVersion: currentVersion,
      latestVersion: '9.9.9',
      available: true,
      releasePageUrl: UpdateService.releasePageUrl,
      downloadUrl: 'https://github.com/example/app.apk',
    );
  }
}

void main() {
  testWidgets('renders the split dashboard with single scrollable album rows', (
    tester,
  ) async {
    final fixture = await _fixture();
    await _pump(tester, fixture);

    expect(find.text('Jellyfin'), findsOneWidget);
    expect(find.text('Music library · Test server'), findsOneWidget);
    expect(find.text('Recently played'), findsOneWidget);
    expect(find.text('Recently added'), findsOneWidget);
    expect(find.text('Random'), findsOneWidget);
    expect(find.text('Artists'), findsOneWidget);
    expect(find.text('Nothing playing'), findsOneWidget);
    expect(find.text('Album A'), findsWidgets);
    expect(find.text('Album F'), findsOneWidget);
    expect(find.text('Album new-1'), findsOneWidget);
    expect(find.text('Album r6'), findsOneWidget);
    expect(find.bySemanticsLabel('Shuffle random albums'), findsOneWidget);
    expect(find.byKey(const ValueKey('status-ribbon')), findsOneWidget);
    expect(find.bySemanticsLabel('Volume down'), findsOneWidget);
    expect(find.bySemanticsLabel('Volume up'), findsOneWidget);
    // Six albums per section are laid out in one horizontal row.
    expect(
      tester.getRect(find.text('Album D')).top,
      closeTo(tester.getRect(find.text('Album A')).top, 0.1),
    );

    for (final title in const ['Recently played', 'Recently added', 'Random']) {
      final rowFinder = find.byKey(ValueKey('album-row-$title'));
      expect(rowFinder, findsOneWidget);
      final scrollView = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: rowFinder,
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(scrollView.scrollDirection, Axis.horizontal);
      final scrollable = tester.state<ScrollableState>(
        find.descendant(of: rowFinder, matching: find.byType(Scrollable)),
      );
      expect(scrollable.position.pixels, 0);
      await tester.ensureVisible(rowFinder);
      await tester.pumpAndSettle();
      await tester.drag(rowFinder, const Offset(-260, 0));
      await tester.pumpAndSettle();
      expect(
        scrollable.position.pixels,
        greaterThan(0),
        reason: '$title should scroll horizontally',
      );
    }

    // The dashboard is the root route: it has no back or Home tile.
    expect(find.bySemanticsLabel('Back'), findsNothing);
    expect(find.bySemanticsLabel('Home'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows active track and transport in the Now Playing deck', (
    tester,
  ) async {
    final fixture = await _fixture();
    fixture.gateway.tracks = {
      'album-a': [
        track('a1', albumId: 'album-a', albumName: 'Album A'),
        track('a2', albumId: 'album-a', albumName: 'Album A', index: 2),
      ],
    };
    await fixture.playback.playAlbum(album('album-a'));
    await _pump(tester, fixture);

    expect(find.text('Track a1'), findsOneWidget);
    expect(find.text('Artist 1 · Album A'), findsOneWidget);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.bySemanticsLabel('Pause music'), findsOneWidget);
    expect(find.bySemanticsLabel('Previous track'), findsOneWidget);
    expect(find.bySemanticsLabel('Next track'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Pause music'));
    await tester.pumpAndSettle();
    expect(fixture.playback.playing, isFalse);
    expect(find.bySemanticsLabel('Play music'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await fixture.playback.stop();
  });

  testWidgets('tapping the Now Playing cover opens the playing album', (
    tester,
  ) async {
    final fixture = await _fixture();
    fixture.gateway.tracks = {
      'album-a': [track('a1', albumId: 'album-a', albumName: 'Album A')],
    };
    await fixture.playback.playAlbum(album('album-a'));
    await _pump(tester, fixture);

    expect(
      find.byKey(const ValueKey('jellyfin-now-playing-cover')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('jellyfin-now-playing-cover')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('jellyfin-album-progress-card')),
      findsOneWidget,
    );
    expect(find.text('Album album-a'), findsOneWidget);
    expect(fixture.playback.currentItem?.trackId, 'a1');

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Recently played'), findsOneWidget);
    await fixture.playback.stop();
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the genre prompt when no genres are selected', (
    tester,
  ) async {
    final fixture = await _fixture(genres: const []);
    await _pump(tester, fixture);

    expect(find.text('Choose up to 5 genres in Settings.'), findsOneWidget);
    expect(find.bySemanticsLabel('Shuffle random albums'), findsNothing);
    expect(fixture.gateway.randomCalls, 0);
  });

  testWidgets('shows an inline error with retry when the server fails', (
    tester,
  ) async {
    final fixture = await _fixture();
    fixture.gateway.error = JellyfinUnreachable('offline');
    await _pump(tester, fixture);

    expect(
      find.text('Jellyfin is unreachable. Check the server and try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.bySemanticsLabel('Shuffle random albums'), findsNothing);
  });

  testWidgets('favorites tab shows a scrollable album grid', (tester) async {
    final fixture = await _fixture();
    fixture.gateway.favorites = [
      album('fav-1'),
      album('fav-2'),
      album('fav-3'),
    ];
    await _pump(tester, fixture);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Album fav-1'), findsOneWidget);
    expect(find.text('Album fav-2'), findsOneWidget);
    expect(find.text('Album fav-3'), findsOneWidget);
    expect(find.text('Recently played'), findsNothing);
    expect(fixture.gateway.favoriteCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('favorites tab shows No favorites when empty', (tester) async {
    final fixture = await _fixture();
    await _pump(tester, fixture);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('No favorites'), findsOneWidget);
    expect(find.text('Recently played'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('openAlbum opens the album page and Back returns to Albums', (
    tester,
  ) async {
    final fixture = await _fixture();
    fixture.gateway.tracks = {
      'album-a': [track('a1', albumId: 'album-a', albumName: 'Album A')],
    };

    await _pump(tester, fixture, openAlbum: album('album-a'));

    expect(find.text('Album album-a'), findsWidgets);
    expect(find.text('Tracks'), findsNothing);
    expect(find.text('1 track · 3 min'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back').last);
    await tester.pumpAndSettle();

    expect(find.text('Recently played'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'settings button carries the update dot when a release is ready',
    (tester) async {
      final fixture = await _fixture();
      final update = UpdateController(
        FakeSystemPlatform(),
        service: _AvailableUpdateService(),
      );
      await update.check();
      await _pump(tester, fixture, onOpenSettings: () {}, update: update);

      expect(find.bySemanticsLabel('Open settings'), findsOneWidget);
      expect(find.byKey(const ValueKey('settings-update-dot')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dashboard fits all three viewport tiers in both themes', (
    tester,
  ) async {
    const sizes = [Size(1280, 800), Size(1280, 720), Size(1024, 600)];
    for (final size in sizes) {
      for (final dark in const [false, true]) {
        final fixture = await _fixture();
        await _pump(
          tester,
          fixture,
          size: size,
          dark: dark,
          onOpenSettings: () {},
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'dashboard overflow at $size dark=$dark',
        );
      }
    }
  });
}
