import 'package:cardash_jellyfin/core/display_controller.dart';
import 'package:cardash_jellyfin/core/theme/app_theme.dart';
import 'package:cardash_jellyfin/core/theme/theme_controller.dart';
import 'package:cardash_jellyfin/core/theme/theme_preference.dart';
import 'package:cardash_jellyfin/data/models/jellyfin_models.dart';
import 'package:cardash_jellyfin/data/models/system_status.dart';
import 'package:cardash_jellyfin/data/models/update_info.dart';
import 'package:cardash_jellyfin/data/repositories/settings_repository.dart';
import 'package:cardash_jellyfin/data/services/jellyfin_service.dart';
import 'package:cardash_jellyfin/data/services/native_bridge.dart';
import 'package:cardash_jellyfin/data/services/secure_store.dart';
import 'package:cardash_jellyfin/features/home/system_controller.dart';
import 'package:cardash_jellyfin/features/settings/jellyfin_controller.dart';
import 'package:cardash_jellyfin/features/settings/settings_screen.dart';
import 'package:cardash_jellyfin/features/settings/update_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SystemPlatform implements LauncherPlatform {
  @override
  Future<VolumeInfo> getVolume() async => const VolumeInfo();

  @override
  Future<void> setVolume(int index) async {}

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

  @override
  Future<bool> openUrl(String url) async => true;

  @override
  Future<UpdateInstallResult> downloadAndInstallUpdate(String url) async {
    return const UpdateInstallResult(started: false, permissionRequired: false);
  }
}

class _SecureStore implements SecureStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}

class _JellyfinGateway implements JellyfinGateway {
  @override
  Future<JellyfinServerInfo> serverInfo(Uri baseUrl) async {
    return const JellyfinServerInfo(name: 'DarkTower', version: '12.2.0');
  }

  @override
  Future<JellyfinQuickConnect> startQuickConnect(
    Uri baseUrl, {
    required String deviceId,
  }) async {
    return const JellyfinQuickConnect(code: '491006', secret: 'secret');
  }

  @override
  Future<bool> isQuickConnectApproved(Uri baseUrl, String secret) async {
    return false;
  }

  @override
  Future<JellyfinSession> authenticateQuickConnect(
    Uri baseUrl,
    String secret, {
    required String deviceId,
  }) async {
    return const JellyfinSession(
      accessToken: 'token-1',
      userId: 'user-1',
      userName: 'wasp',
    );
  }

  @override
  Future<JellyfinUser> currentUser(Uri baseUrl, String token) async {
    return const JellyfinUser(id: 'user-1', name: 'wasp');
  }

  @override
  void close() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings shows General, Jellyfin and Updates only', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsRepository(prefs);
    await settings.setThemePreference(ThemePreference.light);
    final platform = _SystemPlatform();
    final theme = ThemeController(settings);
    addTearDown(theme.dispose);
    final display = DisplayController(platform, settings);
    await display.initialize();
    final system = SystemController(platform);
    addTearDown(system.dispose);
    final update = UpdateController(platform);
    addTearDown(update.dispose);
    final jellyfin = JellyfinController(
      settings,
      _JellyfinGateway(),
      _SecureStore(),
    );
    await jellyfin.initialize();
    addTearDown(jellyfin.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider.value(value: display),
          ChangeNotifierProvider.value(value: system),
          ChangeNotifierProvider.value(value: jellyfin),
          ChangeNotifierProvider.value(value: update),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Accent'), findsOneWidget);
    expect(find.text('Prevent CarDash Jellyfin from sleeping'), findsOneWidget);
    expect(find.text('Jellyfin'), findsWidgets);
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('CarDash Jellyfin updates'), findsOneWidget);
    expect(find.text('CarDash Jellyfin 1.0.1 · Android 10+'), findsOneWidget);

    // The trimmed app has no launcher, media-access, OBD, speed, temperature
    // or PIN sections.
    expect(find.text('OBD-II'), findsNothing);
    expect(find.text('Speed'), findsNothing);
    expect(find.text('Temperature'), findsNothing);
    expect(find.text('Security'), findsNothing);
    expect(find.text('Home buttons'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
