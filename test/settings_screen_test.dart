import 'package:cardash_jellyfin/core/app_version.dart';
import 'package:cardash_jellyfin/core/display_controller.dart';
import 'package:cardash_jellyfin/core/theme/app_theme.dart';
import 'package:cardash_jellyfin/core/theme/theme_controller.dart';
import 'package:cardash_jellyfin/core/theme/theme_preference.dart';
import 'package:cardash_jellyfin/core/widgets/cockpit_switch.dart';
import 'package:cardash_jellyfin/data/models/jellyfin_library.dart';
import 'package:cardash_jellyfin/data/repositories/settings_repository.dart';
import 'package:cardash_jellyfin/data/services/jellyfin_library_service.dart';
import 'package:cardash_jellyfin/features/home/system_controller.dart';
import 'package:cardash_jellyfin/features/jellyfin/jellyfin_playback_controller.dart';
import 'package:cardash_jellyfin/features/settings/general_settings_screen.dart';
import 'package:cardash_jellyfin/features/settings/jellyfin_controller.dart';
import 'package:cardash_jellyfin/features/settings/jellyfin_detail_screen.dart';
import 'package:cardash_jellyfin/features/settings/playback_settings_screen.dart';
import 'package:cardash_jellyfin/features/settings/settings_hub_screen.dart';
import 'package:cardash_jellyfin/features/settings/update_controller.dart';
import 'package:cardash_jellyfin/features/settings/updates_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'jellyfin_fakes.dart';

class _SettingsHarness {
  _SettingsHarness({
    required this.theme,
    required this.display,
    required this.system,
    required this.update,
    required this.jellyfin,
    required this.library,
    required this.gateway,
    required this.playback,
  });

  final ThemeController theme;
  final DisplayController display;
  final SystemController system;
  final UpdateController update;
  final JellyfinController jellyfin;
  final JellyfinLibraryService library;
  final FakeJellyfinLibraryGateway gateway;
  final JellyfinPlaybackController playback;
  bool _disposed = false;

  static Future<_SettingsHarness> create() async {
    final jellyfin = await configuredJellyfinController();
    await jellyfin.checkNow();
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsRepository(prefs);
    await settings.setThemePreference(ThemePreference.light);
    final platform = FakeSystemPlatform();
    final theme = ThemeController(settings);
    final display = DisplayController(platform, settings);
    await display.initialize();
    final system = SystemController(platform);
    final update = UpdateController(platform);
    final gateway = FakeJellyfinLibraryGateway()
      ..genres = const ['Metal', 'Rock', 'Jazz', 'Pop', 'Folk', 'Blues'];
    final library = testLibraryService(jellyfin, gateway);
    final playback = JellyfinPlaybackController(
      FakeJellyfinPlaybackPlatform(),
      library,
      jellyfin,
      pollInterval: const Duration(hours: 1),
    );
    return _SettingsHarness(
      theme: theme,
      display: display,
      system: system,
      update: update,
      jellyfin: jellyfin,
      library: library,
      gateway: gateway,
      playback: playback,
    );
  }

  Widget wrap(Widget child, {bool dark = true}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: display),
        ChangeNotifierProvider.value(value: system),
        ChangeNotifierProvider.value(value: update),
        ChangeNotifierProvider.value(value: jellyfin),
        Provider<JellyfinLibraryService>.value(value: library),
        ChangeNotifierProvider.value(value: playback),
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: child,
      ),
    );
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    playback.dispose();
    jellyfin.dispose();
    theme.dispose();
    display.dispose();
    system.dispose();
    update.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings hub shows four categories and opens detail screens', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final harness = await _SettingsHarness.create();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(SettingsHubScreen(playback: harness.playback)),
    );
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Jellyfin'), findsOneWidget);
    expect(find.text('Playback'), findsOneWidget);
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('Light theme · Mint accent'), findsOneWidget);
    expect(find.text('Connected · Test server'), findsOneWidget);
    expect(find.text('Direct · No genres'), findsOneWidget);
    expect(find.text('Version $appVersion'), findsOneWidget);
    expect(find.text('OBD-II'), findsNothing);
    expect(find.text('Speed'), findsNothing);
    expect(find.text('Temperature'), findsNothing);
    expect(find.text('Security'), findsNothing);
    expect(find.text('Car data'), findsNothing);
    expect(find.text('Home buttons'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('General'));
    await tester.pumpAndSettle();
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Accent color'), findsOneWidget);
    expect(find.text('Keep screen awake'), findsOneWidget);
    expect(find.text('Night window'), findsOneWidget);
    expect(find.text('CarDash Jellyfin'), findsOneWidget);
    expect(find.byType(CockpitSwitch), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.bySemanticsLabel('Theme dark'));
    await tester.pumpAndSettle();
    expect(harness.theme.preference, ThemePreference.dark);
    await tester.tap(find.bySemanticsLabel('Sky accent'));
    await tester.pumpAndSettle();
    expect(harness.theme.accent.label, 'Sky');
    await tester.tap(find.byType(CockpitSwitch));
    await tester.pumpAndSettle();
    expect(harness.display.keepScreenOn, isFalse);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Playback'), findsOneWidget);

    await tester.tap(find.text('Jellyfin'));
    await tester.pumpAndSettle();
    expect(find.text('Jellyfin server'), findsOneWidget);
    expect(find.text('Connected · Test server'), findsOneWidget);
    expect(find.text('Signed in as'), findsOneWidget);
    expect(find.text('wasp'), findsOneWidget);
    expect(find.text('https://jellyfin.example.com'), findsOneWidget);
    expect(find.text('Remove pairing'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playback'));
    await tester.pumpAndSettle();
    expect(find.text('Streaming quality'), findsOneWidget);
    expect(find.text('Random genres'), findsOneWidget);
    expect(find.text('Playback notifications'), findsOneWidget);
    expect(find.text('Direct'), findsOneWidget);
    expect(find.text('Original'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.bySemanticsLabel('Streaming quality 320 kbps'));
    await tester.pumpAndSettle();
    expect(harness.jellyfin.audioQuality, JellyfinAudioQuality.kbps320);
    expect(find.text('Transcodes to MP3 at 320 kbps.'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Choose up to five genre families'), findsOneWidget);
    await tester.tap(find.text('Metal'));
    await tester.pump();
    await tester.tap(find.text('Jazz'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(harness.jellyfin.genreSelections.map((entry) => entry.label), [
      'Metal',
      'Jazz',
    ]);

    expect(find.text('Allow'), findsOneWidget);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.text('Allowed'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('320 kbps · 2 genres'), findsOneWidget);

    await tester.tap(find.text('Updates'));
    await tester.pumpAndSettle();
    expect(find.text('CarDash Jellyfin updates'), findsOneWidget);
    expect(find.text('Version $appVersion'), findsWidgets);
    expect(find.text('Check for updates'), findsOneWidget);
    expect(find.text('Release page'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    harness.dispose();
  });

  testWidgets('all settings screens fit every viewport in both themes', (
    tester,
  ) async {
    const sizes = [Size(1280, 800), Size(1280, 720), Size(1024, 600)];
    final harness = await _SettingsHarness.create();
    addTearDown(harness.dispose);
    final screens = <Widget>[
      SettingsHubScreen(playback: harness.playback),
      const GeneralSettingsScreen(),
      const JellyfinDetailScreen(),
      PlaybackSettingsScreen(playback: harness.playback),
      const UpdatesSettingsScreen(),
    ];
    for (final size in sizes) {
      for (final dark in const [false, true]) {
        await tester.binding.setSurfaceSize(size);
        for (final screen in screens) {
          await tester.pumpWidget(harness.wrap(screen, dark: dark));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'overflow on ${screen.runtimeType} at $size dark=$dark',
          );
        }
      }
    }
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SizedBox.shrink());
    harness.dispose();
  });
}
