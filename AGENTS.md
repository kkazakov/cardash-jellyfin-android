# CarDash Jellyfin — Agent Guide

## 1. Project Overview

CarDash Jellyfin is a standalone Flutter/Dart Android Jellyfin music client for
a car tablet. It contains the Jellyfin dashboard, album page, Quick Connect
pairing, genre grouping, streaming-quality choice and Media3 background
playback extracted from the CarDash launcher. The launcher, OBD-II, speed,
weather, notification-listener and PIN features are intentionally absent.

Stack: Flutter 3.47.8 / Dart 3.13.7, Android minSdk 29 (Android 10),
compile/targetSdk 36, Kotlin bridges, AGP 9.1.0, Gradle 9.3.1, JDK 21. Package
`com.wasp.cardash_jellyfin`. Landscape-only, tablet-first (1280×800).

You are the implementation agent: keep the app buildable, tested, documented,
committed, and pushed. Always call this project **CarDash Jellyfin**.

## 2. Commands

Run from the repository root. `$HOME/.pub-cache` and `$HOME/.gradle` are
read-only in the sandbox, so use the gitignored `.toolchain/` caches:

```bash
export PUB_CACHE="$PWD/.toolchain/pub-cache"
export GRADLE_USER_HOME="$PWD/.toolchain/gradle"
export JAVA_HOME=/tmp/cardash-tools/jdk-21.0.13+9
export ANDROID_HOME=/tmp/cardash-tools/android-sdk
export PATH="/tmp/cardash-tools/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
export FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true

flutter pub get
flutter analyze
flutter test
./tool/check.sh                       # analyze + format check + tests
flutter build apk --debug
flutter build apk --release --target-platform android-arm,android-arm64,android-x64
./tool/emulator.sh 35                 # only if an AVD is installed
./tool/install.sh debug
```

This machine currently has **no AVDs or system images** and the remote ADB host
`100.101.102.21:5037` is unreachable. Emulator/device verification is optional;
the widget tests are the parity gate.

## 3. Architecture

- `lib/core/` — theme tokens (`AppColors`, `AccentChoice`), `AppTheme`,
  `ThemeController`, `DisplayController` (keep-awake), reusable widgets.
- `lib/data/models/` — Jellyfin library/connection/playback, `MediaPlayback`,
  `VolumeInfo`, update models.
- `lib/data/services/` — `NativeBridge` (volume/keep-awake/update),
  `UpdateService`, Jellyfin Quick Connect + library gateway,
  `JellyfinGenreCatalog`, `JellyfinLibraryService`,
  `JellyfinPlaybackPlatform`/`NativeJellyfinPlayback`, secure-store adapter.
- `lib/data/repositories/` — `SettingsRepository`, the SSOT for theme, accent,
  night window, keep-awake, the Jellyfin URL/enable flag, device id, selected
  genre families and streaming quality.
- `lib/features/jellyfin/` — dashboard controller/screen, album screen,
  app-level `JellyfinPlaybackController`, status strip and back button.
- `lib/features/home/` — volume-only `SystemController`.
- `lib/features/settings/` — trimmed Settings screen, Jellyfin card,
  `JellyfinController` (Quick Connect session), genre dialog, update controller.
- `android/app/src/main/kotlin/com/wasp/cardash_jellyfin/` — `MainActivity`,
  `SystemBridge` + `SyuVolumeBridge` (volume), `UpdateBridge` (installer),
  `JellyfinPlaybackService` (Media3), `JellyfinPlaybackBridge`,
  `JellyfinPlaybackReporter`.
- `tool/` — check/install/emulator/screenshot/Gogs release scripts.
  `docs/` — implementation plan and screenshots.

Rules:
- Persisted configuration goes through `SettingsRepository`; never add ad-hoc
  SharedPreferences keys in widgets.
- Controllers are `ChangeNotifier`s consumed with `provider`; no business logic
  in widgets.
- Android behavior lives behind `LauncherPlatform` so controllers stay testable.
- The root route is the dashboard when a saved URL + token exist, otherwise the
  trimmed Settings screen with the URL field visible.
- No launcher, HOME role, app list, OBD, weather, telemetry, PIN or notification
  listener may be reintroduced.

## 4. Conventions

- Use `context.colors` / `AppTheme` tokens, not hard-coded colors in widgets.
- All UI copy is sentence case (except the CarDash Jellyfin name). Keep copy
  short and functional.
- New native methods: add them to `LauncherPlatform`, `NativeBridge`, the
  relevant Kotlin bridge and the test fake if used. The Media3 playback commands
  are the exception: they live behind `JellyfinPlaybackPlatform` /
  `NativeJellyfinPlayback` and `JellyfinPlaybackBridge`.
- Tests: fake `LauncherPlatform` / `SecureStore`;
  `SharedPreferences.setMockInitialValues({})`; widget tests wrap in
  `MaterialApp(theme: AppTheme.light())`. Jellyfin tests use
  `test/jellyfin_fakes.dart`. Test files live in `test/` and end with
  `_test.dart`.
- Run `dart format lib test` before committing. Conventional Commits (`feat:`,
  `fix:`, `docs:`, `chore:`). After every commit, push to `origin`
  (`git push origin main`); never force-push.
- Update this file, `README.md` and `docs/` in the same commit as any behavior
  change.
- Keep the UI fast: no large blur layers, no continuously running decorative
  animation, prefer implicit animations under ~250 ms.

## 5. Boundaries

- NEVER embed a third-party app's UI, add overlays, kiosk/root features, or
  launcher behavior.
- NEVER change the application ID, landscape lock or minSdk without human
  confirmation.
- NEVER store, log, or display the Jellyfin access token outside the secure
  store / in-memory native queue. The token never goes in a URL or a log.
- INTERNET, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`,
  `POST_NOTIFICATIONS` and `REQUEST_INSTALL_PACKAGES` are approved only for the
  user-configured Jellyfin server, the app's own media notification/playback,
  and the public release check/installer.
- NEVER commit `android/local.properties`, keystores, build outputs, APKs or
  secrets.
- REQUIRE human confirmation before changing signing configuration or the
  repository remote.

## 6. Gotchas

- Use JDK 21 for Gradle; the machine default may be newer.
- Do not add the Kotlin Gradle plugin: the Flutter template uses AGP 9.1's
  built-in Kotlin support (`android.builtInKotlin=false`, `android.newDsl=false`
  are preserved).
- Impeller stays disabled through
  `io.flutter.embedding.android.EnableImpeller=false` in the **`<application>`**
  block. Flutter ignores this key under `<activity>`;
  `test/manifest_impeller_test.dart` enforces the placement.
- Immersive mode is reapplied on every `resumed` lifecycle event; Android may
  restore system bars after dialogs or the keyboard.
- `MainActivity` consumes hardware volume keys and adjusts `STREAM_MUSIC` while
  the app is foreground, unless `AudioManager.isVolumeFixed` is true.
  `SystemBridge.setVolume` falls back to relative `adjustStreamVolume` steps when
  a unit ignores absolute writes, then to a `FLAG_SHOW_UI` write. The 1.6 s
  settle window in `SystemController` keeps an unconfirmed write from snapping
  back. Preserve this path.
- FYT/Syu head units own the amplifier in the MCU. `SyuVolumeBridge` binds
  `com.syu.ms` (`app.ToolkitService`, action `com.syu.ms.toolkit`), fetches
  module 4 and sends `cmd(0, [level])` for the absolute master volume (0–36).
  It also subscribes to level/mute updates. Never make the vendor bind a hard
  dependency and never let a failed binder call crash the app.
- `FLAG_KEEP_SCREEN_ON` is controlled by `DisplayController` from
  `display.keepScreenOn` (default on) through `SystemBridge`; do not hard-code
  it in `MainActivity` or use a wake lock.
- The status strip is deliberately **time + Home** only. Home is hidden on the
  dashboard (the root route) and shown on the album page. The dashboard back
  button exits the app when there is nothing to pop. Do not restore speed,
  temperature or other launcher metrics.
- The dashboard header has a Settings button so the trimmed Settings screen is
  reachable after pairing. This is the one navigation addition beyond the
  carried Jellyfin screens.
- Quick Connect is the only sign-in path. Never add a username/password form.
  A rejected token disables the integration and clears the token; an unreachable
  server keeps the token and retries with 5–60 s backoff.
- Jellyfin 12.2 API contract: `/Items?userId=...` (there is no
  `/Users/{userId}/Items` path); `/Genres` requires a `parentId` of a `music`
  view from `/UserViews`; `genres` is pipe-delimited and OR-ed; `/Items/Latest`
  returns a bare array; auth is the `Authorization: MediaBrowser Client=...,
  Device=..., DeviceId=..., Version=..., Token=...` header. Album `UserData` is
  not updated by track playback, so "recently played" is derived from played
  Audio tracks sorted by `DatePlayed`, deduped by `AlbumId`, capped at 6.
  Stream URLs use `/Audio/{id}/universal`; the native data source adds the auth
  header. Favorites toggle with `POST`/`DELETE /UserFavoriteItems/{itemId}`.
- Jellyfin playback is Media3 1.11.1 in `JellyfinPlaybackService` (foreground
  `mediaPlayback`). `JellyfinPlaybackController` sends the queue and polls
  `getState` every ~700 ms; the service owns the `MediaSession`, audio focus
  and reporter. Focus loss pauses and keeps position, a transient loss resumes
  on gain, a permanent loss abandons focus. Progressive/transcoded streams may
  report no Media3 duration; the bridge falls back to the queued item duration.
- Streaming quality is persisted as `jellyfin.audioQuality`. Direct omits
  `MaxStreamingBitrate`; bitrate choices set `Container=mp3`, `AudioCodec=mp3`,
  `TranscodingContainer=mp3` and `MaxStreamingBitrate`. A change applies to the
  next album.
- Dashboard layout: the controller asks for 6 albums per row; the screen shows 6
  when each card is at least 160 px wide, otherwise 5. The Favorites tab uses
  the same columns in a scrollable grid and shows `No favorites` when empty.
- Updates use a non-blocking public Gogs release check. The Update action
  downloads the APK to cache, validates the package name and versionCode, and
  opens Android's package installer; never install silently. Credentials are
  only used by `tool/gogs_release.sh` and are never committed or printed.
- `android/local.properties` is gitignored and points at
  `/tmp/cardash-tools/android-sdk` and `/tmp/cardash-tools/flutter`.

## 7. Releasing

Remote: `origin` = `https://git.krasi.net/kkazakov/cardash-jellyfin.git`, branch
`main`. The public releases page is
`https://git.krasi.net/kkazakov/cardash-jellyfin/releases`.

Release checklist:

1. Keep `version:` in `pubspec.yaml` and `appVersion` in
   `lib/core/app_version.dart` identical. Increment versionCode.
2. Run `./tool/check.sh`.
3. Build the universal APK:
   `JAVA_HOME=/tmp/cardash-tools/jdk-21.0.13+9 flutter build apk --release --target-platform android-arm,android-arm64,android-x64`
4. Copy to `releases/cardash-jellyfin-<version>.apk`, write
   `releases/cardash-jellyfin-<version>.apk.sha256`, update
   `releases/README.md`, then commit and push.
5. Publish a Gogs release with
   `GOGS_REPO=kkazakov/cardash-jellyfin ./tool/gogs_release.sh v<version> "CarDash Jellyfin <version>" releases/<version>.md`.
   Gogs attachments cap at 32 MB, so link the raw APK from the release body
   instead of attaching it.
6. The release uses the project debug keystore at
   `android/keystore/debug.keystore` (certificate SHA-256
   `C2:8E:5B:0B:E0:F8:27:EE:12:22:B0:62:9F:EE:1C:F2:7E:14:3F:78:95:86:1E:3F:34:15:A6:E5:3A:06:BE:ED`),
   gitignored. Never let Gradle generate a fresh release key.
7. Optional remote-ADB install (`100.101.102.21:5037`) is best-effort; skip it
   silently when unreachable.

## 8. Gogs credentials

- Never commit, print, or paste the Gogs token or web password into chat, commit
  messages, logs, release bodies, or shell history.
- Web credentials live in gitignored `android/keystore/gogs_credentials`
  (mode 600) or `$HOME/.config/cardash/gogs_credentials`.
- API token lives in `android/keystore/gogs_token` or
  `$HOME/.config/cardash/gogs_token`.
- `tool/gogs_release.sh` reads the credentials file; do not pass secrets on the
  command line.
