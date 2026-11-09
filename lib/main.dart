import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/display_controller.dart';
import 'core/theme/theme_controller.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/jellyfin_library_service.dart';
import 'data/services/jellyfin_playback_bridge.dart';
import 'data/services/jellyfin_service.dart';
import 'data/services/native_bridge.dart';
import 'data/services/secure_store.dart';
import 'features/home/system_controller.dart';
import 'features/jellyfin/jellyfin_playback_controller.dart';
import 'features/settings/jellyfin_controller.dart';
import 'features/settings/update_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  final settings = SettingsRepository(preferences);
  final platform = NativeBridge();

  final themeController = ThemeController(settings);
  final displayController = DisplayController(platform, settings);
  await displayController.initialize();
  final systemController = SystemController(platform);
  final updateController = UpdateController(platform);
  final jellyfinGateway = HttpJellyfinGateway();
  final jellyfinController = JellyfinController(
    settings,
    jellyfinGateway,
    FlutterSecureStore(),
  );
  await jellyfinController.initialize();
  // First run: show the URL field immediately instead of asking the user to
  // find the Jellyfin switch. A saved URL means the switch is the user's call.
  if (!jellyfinController.enabled && !jellyfinController.hasServerUrl) {
    await jellyfinController.setEnabled(true);
  }
  final jellyfinLibrary = JellyfinLibraryService(
    connectionProvider: () => jellyfinController.connection,
    gateway: jellyfinGateway,
    audioQualityProvider: () => jellyfinController.audioQuality,
  );
  final jellyfinPlayback = JellyfinPlaybackController(
    NativeJellyfinPlayback(),
    jellyfinLibrary,
    jellyfinController,
  );
  jellyfinController.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeController),
        ChangeNotifierProvider.value(value: displayController),
        ChangeNotifierProvider.value(value: systemController),
        ChangeNotifierProvider.value(value: jellyfinController),
        Provider<JellyfinLibraryService>.value(value: jellyfinLibrary),
        ChangeNotifierProvider.value(value: jellyfinPlayback),
        ChangeNotifierProvider.value(value: updateController),
      ],
      child: const CarDashJellyfinApp(),
    ),
  );
}
