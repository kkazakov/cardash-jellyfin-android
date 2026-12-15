import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/display_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/home/system_controller.dart';
import 'features/jellyfin/jellyfin_dashboard_screen.dart';
import 'features/jellyfin/jellyfin_playback_controller.dart';
import 'features/settings/jellyfin_controller.dart';
import 'features/settings/jellyfin_detail_screen.dart';
import 'features/settings/settings_hub_screen.dart';
import 'features/settings/update_controller.dart';

class CarDashJellyfinApp extends StatefulWidget {
  const CarDashJellyfinApp({super.key});

  @override
  State<CarDashJellyfinApp> createState() => _CarDashJellyfinAppState();
}

class _CarDashJellyfinAppState extends State<CarDashJellyfinApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applyOrientation();
      context.read<SystemController>().start();
      unawaited(context.read<UpdateController>().start());
      unawaited(context.read<JellyfinPlaybackController>().restore());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final system = context.read<SystemController>();
    switch (state) {
      case AppLifecycleState.resumed:
        _applyOrientation();
        context.read<ThemeController>().refreshNow();
        system.start();
        unawaited(context.read<DisplayController>().apply());
        unawaited(context.read<UpdateController>().start());
        context.read<JellyfinController>().onAppResumed();
        context.read<JellyfinPlaybackController>().onAppResumed();
      case AppLifecycleState.inactive:
        // The system volume panel and permission dialogs can make the activity
        // inactive without hiding it. Keep polling so the volume stays in sync.
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        system.stop();
        context.read<JellyfinPlaybackController>().onAppPaused();
      case AppLifecycleState.detached:
        system.stop();
        context.read<JellyfinPlaybackController>().onAppPaused();
    }
  }

  Future<void> _applyOrientation() async {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();
    final lightTheme = AppTheme.light(accent: themeController.accent);
    final darkTheme = AppTheme.dark(accent: themeController.accent);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CarDash Jellyfin',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeController.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 260),
      themeAnimationCurve: Curves.easeOutCubic,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.15,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const _AppHome(),
    );
  }
}

/// Dashboard once Jellyfin is paired; otherwise the Settings Hub. On first run
/// the Jellyfin detail opens automatically so the URL field is immediately
/// visible.
class _AppHome extends StatefulWidget {
  const _AppHome();

  @override
  State<_AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<_AppHome> {
  bool _openedFirstRunSetup = false;

  @override
  Widget build(BuildContext context) {
    final jellyfin = context.watch<JellyfinController>();
    final playback = context.read<JellyfinPlaybackController>();
    if (!jellyfin.configured) {
      if (!jellyfin.hasServerUrl && !_openedFirstRunSetup) {
        _openedFirstRunSetup = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final controller = context.read<JellyfinController>();
          if (controller.configured || controller.hasServerUrl) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const JellyfinDetailScreen(),
            ),
          );
        });
      }
      return SettingsHubScreen(playback: playback);
    }
    return JellyfinDashboardScreen(
      onOpenSettings: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SettingsHubScreen(playback: playback),
          ),
        );
      },
    );
  }
}
