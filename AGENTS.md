# CarDash Jellyfin — Agent Guide

## 1. Project Overview

CarDash Jellyfin is a standalone Flutter/Dart Android Jellyfin music client for
a car tablet. It contains the Jellyfin dashboard, album player, Quick Connect
pairing, genre grouping, streaming-quality choice and Media3 background
playback extracted from the CarDash launcher. The launcher, OBD-II, speed,
weather, notification-listener, apps and PIN features are intentionally absent.

The UI follows the **CarDash Mica** design language: cool Basalt dark and Mist
light themes, hairline 1.25 dp edges, 14–24 dp radii, Manrope 700 titles / 800
readings with a 1.12× interface text scale and 18 sp caption floor, a raised
Back button beside the title with full-width body below (no left rail), a
framed time-only Status Ribbon, a 2×2 Settings Hub opening dedicated
large-control panels, a split Jellyfin dashboard (persistent Now Playing deck +
single-row scrollable library) and a split album player (player panel +
tracklist). The
genre picker is a full-screen two-column overlay.

Stack: Flutter 3.47.8 / Dart 3.13.7, Android minSdk 29 (Android 10),
compile/targetSdk 36, Kotlin bridges, AGP 9.1.0, Gradle 9.3.1, JDK 21. Package
`com.wasp.cardash_jellyfin`. Landscape-only, tablet-first, responsive to
1280×800, 1280×720 and 1024×600.

You are the implementation agent: keep the app buildable, tested, documented,
committed, and pushed. Always call this project **CarDash Jellyfin**.

## 2. Commands

Run from the repository root. `$HOME/.pub-cache` and `$HOME/.gradle` may be
read-only, so use the gitignored `.toolchain/` caches. On this workstation the
SDK/toolchain usually lives under `$HOME/.local/cardash-toolchain/*`; older
`/tmp/cardash-tools/*` paths are fallbacks.

```bash
export JAVA_HOME="$HOME/.local/cardash-toolchain/jdk-21.0.13.1+2"
export ANDROID_HOME="$HOME/.local/cardash-toolchain/android-sdk"
export PUB_CACHE="$PWD/.toolchain/pub-cache"
export GRADLE_USER_HOME="$PWD/.toolchain/gradle"
export PATH="$HOME/.local/cardash-toolchain/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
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

- `lib/core/theme/` — **Mica** tokens (`AppColors` Basalt/Mist plus
  `flatSurface` / `raisedSurface` helpers, `surfaceLayer`, `borderStrong`,
  `borderBright`, `inkDim`, `dangerSoft`, etc.), `AccentChoice` (storage keys
  preserved: `green` = Mint, plus Sky, Amber, Rose, Violet, Teal), `AppTheme`
  (Manrope 700 titles / 800 readings, 8 dp slider, 14 dp inputs), `LayoutScale`
  (standard/wide/compact tiers with 1.12 text scale, 18 sp caption floor and
  `playerWidth`), `ThemeController`, `ThemePreference`.
- `lib/core/widgets/` — `CockpitPanel` (flat or raised mica surface),
  `CockpitButton`, `CockpitSwitch`, `SubpageHeader` (Back + title + ribbon),
  `SubpageShell` (full-width body), `StatusRibbon` (time-only),
  `showHorizonOverlay`, `AlbumArtwork` (deterministic offline placeholder),
  `MiniEqualizer`, plus `Pressable`, `AppIcon`.
- `lib/core/display_controller.dart` — keep-awake flag.
- `lib/data/models/` — Jellyfin library/connection/playback, `MediaPlayback`,
  `VolumeInfo`, `UpdateInfo`.
- `lib/data/services/` — `NativeBridge` (`LauncherPlatform` for volume and
  keep-awake), `UpdateService` (public GitHub releases API), Jellyfin Quick
  Connect + library gateway, `JellyfinGenreCatalog`,
  `JellyfinLibraryService`, `JellyfinPlaybackPlatform` /
  `NativeJellyfinPlayback`, secure-store adapter.
- `lib/data/repositories/settings_repository.dart` — single source of truth for
  theme, accent, night window, keep-awake, the Jellyfin URL/enable flag, device
  id, selected genre families and streaming quality.
- `lib/features/jellyfin/` — `JellyfinDashboardController` (up to 6 albums per
  section), `JellyfinDashboardScreen` (split Now Playing deck + tabs +
  single-row scrollable album rows in one vertical scroll; tapping the Now
  Playing cover opens the active album), `JellyfinAlbumScreen` (split player
  panel + tracklist), app-level `JellyfinPlaybackController`,
  `duration_format.dart`.
- `lib/features/settings/` — `SettingsHubScreen` (2×2: General, Jellyfin,
  Playback, Updates), `GeneralSettingsScreen`, `JellyfinDetailScreen`,
  `PlaybackSettingsScreen`, `UpdatesSettingsScreen`, `settings_widgets.dart`,
  `JellyfinController` (Quick Connect session), `JellyfinGenreDialog`
  (full-screen two-column overlay), `UpdateController`.
- `lib/features/home/system_controller.dart` — volume-only controller with the
  1.6 s settle window.
- `android/app/src/main/kotlin/com/wasp/cardash_jellyfin/` — `MainActivity`,
  `SystemBridge` + `SyuVolumeBridge` (volume), `UpdateBridge` (GitHub release
  download + installer), `JellyfinPlaybackService` (Media3),
  `JellyfinPlaybackBridge`, `JellyfinPlaybackReporter`.
- `tool/` — check/install/emulator/screenshot scripts. `docs/` —
  implementation plan and screenshots (`docs/screenshots/`).

Rules:
- Persisted configuration goes through `SettingsRepository`; never add ad-hoc
  SharedPreferences keys in widgets.
- Controllers are `ChangeNotifier`s consumed with `provider`; no business logic
  in widgets.
- Android behavior lives behind `LauncherPlatform` so controllers stay testable.
- The root route is the dashboard when a saved URL + token exist, otherwise the
  Settings Hub. On first run (no saved URL) the Jellyfin detail screen opens
  automatically so the URL field is immediately visible. After pairing it pops
  to the dashboard.
- Quick Connect is the only sign-in path. Never add a username/password form.
- No launcher, HOME role, app list, OBD, speed, temperature, weather, telemetry,
  PIN or notification-listener feature may be reintroduced.

## 4. Conventions

- Use `context.colors` and `context.layout` (`LayoutScale`) for every screen;
  scale base dp/sp design dimensions with `l.dp(...)` / `l.sp(...)`. Never
  hard-code theme colors outside the token files (the deterministic
  `AlbumArtwork` placeholder palette is the one documented exception).
- Use shared Mica widgets: `CockpitPanel` for flat panels and raised/selected
  cards (`raised: true`, optional `glowColor`), `CockpitButton` for actions
  (primary/raised/danger), `CockpitSwitch` for toggles, `SubpageShell` +
  `SubpageHeader` + `StatusRibbon` for every subpage (Back beside title, no
  left rail), `showHorizonOverlay` for full-screen pickers. Use `Pressable` for
  the 110 ms press-scale feedback.
- Mica style: cool low-chroma chrome, 1.25 dp hairline borders, 14–24 dp radii,
  mica sheen only on touch surfaces. Reserve the accent for active/selected
  controls and readings. Do not reintroduce thick 2.5 dp outlines or 30 dp
  panel radii.
- All UI copy is sentence case (except the CarDash Jellyfin name). Keep copy
  short and functional.
- New native methods: add them to `LauncherPlatform`, `NativeBridge`, the
  relevant Kotlin bridge and the test fakes. The Media3 playback commands are
  the exception: they live behind `JellyfinPlaybackPlatform` /
  `NativeJellyfinPlayback` and `JellyfinPlaybackBridge`.
- Tests: fake `LauncherPlatform` / `SecureStore` / Jellyfin gateways;
  `SharedPreferences.setMockInitialValues({})`; widget tests set
  `tester.binding.setSurfaceSize`; wrap in
  `MaterialApp(theme: AppTheme.light/dark())`; use `test/jellyfin_fakes.dart`.
  Test files live in `test/` and end with `_test.dart`.
- Widget tests must pass without overflow at `1280×800`, `1280×720` and
  `1024×600` in both themes. Tests use the Ahem font, so pair long titles with
  `Expanded`/`Flexible` when a row also contains a button.
- Dispose controllers that own timers (playback polling, Jellyfin health,
  automatic theme schedule) inside the test body before Flutter's pending-timer
  check runs; `addTearDown` alone is too late for widget tests.
- Run `dart format lib test` before committing. Conventional Commits (`feat:`,
  `fix:`, `docs:`, `chore:`). After every commit, push to the current branch /
  `origin`; never force-push.
- Update this file, `README.md`, and `docs/IMPLEMENTATION_PLAN.md` in the same
  commit as any behavior change.
- Keep the UI fast: no large blur layers, no continuously running decorative
  animation, prefer implicit animations under ~250 ms. The only persistent
  motion is the playback progress poll and status-ribbon minute timer.

## 5. Boundaries

- NEVER embed a third-party app's UI, add overlays, kiosk/root features, or
  launcher behavior.
- NEVER change the application ID, landscape lock or minSdk without human
  confirmation.
- NEVER store, log, or display the Jellyfin access token outside the secure
  store / in-memory native queue. The token never goes in a URL or a log.
- Permissions remain limited to `INTERNET`, `FOREGROUND_SERVICE`,
  `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `POST_NOTIFICATIONS` and
  `REQUEST_INSTALL_PACKAGES` for the user-configured Jellyfin server, the app's
  own media notification/playback, and the public release check/installer.
- NEVER commit `android/local.properties`, keystores, build outputs, new APKs or
  secrets. Historical 1.0.x APKs already tracked under `releases/` are left
  untouched; new releases attach the APK to the GitHub release asset instead.
- REQUIRE human confirmation before changing signing configuration or the
  repository remote.

## 6. Gotchas

- Use JDK 21 for Gradle; the machine default may be newer. The local toolchain
  is under `$HOME/.local/cardash-toolchain/{flutter,android-sdk,jdk-21.0.13.1+2}`.
- Do not add the Kotlin Gradle plugin: the Flutter template uses AGP 9.1's
  built-in Kotlin support (`android.builtInKotlin=false`, `android.newDsl=false`
  are preserved).
- Impeller stays disabled through
  `io.flutter.embedding.android.EnableImpeller=false` in the **`<application>`**
  block. Flutter ignores this key under `<activity>`;
  `test/manifest_impeller_test.dart` enforces the placement.
- The app is not fullscreen: the Android system bars stay visible. Do not
  reintroduce immersive mode.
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
- Mica status ribbon: time-only on the dashboard and every subpage
  (`StatusRibbon`, `ValueKey('status-ribbon')`, hairline flat surface, 18 dp
  radius). Speed and temperature are launcher telemetry and must not be
  reintroduced. The ribbon keeps `FontFeature.tabularFigures()` and respects
  the 12/24-hour system setting.
- Navigation: the dashboard is the app root and has no Back/Home spine; its
  header has a standalone raised **Settings** button (`Open settings` +
  `ValueKey('settings-update-dot')` when an update is ready). Settings Hub,
  Settings details and the album page use `SubpageShell` with a raised **Back**
  button directly beside the title and full-width content below. Settings Hub
  Back exits the app when it is the root route; otherwise it pops. There is no
  Home tile or left rail. Lock/PIN-style brand marks are not used elsewhere.
- Settings Hub is a 2×2 grid: **General**, **Jellyfin**, **Playback**,
  **Updates**. Jellyfin detail owns the server summary, enabled switch and
  Quick Connect flow. Playback detail owns streaming quality (five horizontal
  cards), Random genres (chips + Edit) and playback notifications permission.
  General owns theme (Light/Dark/Auto cards + schedule pills), six accent
  circles, keep-awake switch and version info. Updates owns check/update/release
  page. Do not re-collapse these into one scrolling settings list.
- Quick Connect: first run auto-opens Jellyfin detail with the URL field;
  `main.dart` auto-enables Jellyfin only when there is no saved URL. The access
  token lives only in secure storage under `jellyfin.accessToken`; the native
  player receives it in memory and sends it as an `Authorization` header. A
  rejected token disables the integration and clears the token; an unreachable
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
- Dashboard layout: content padding from `LayoutScale`, gap 12 dp, left Now
  Playing deck `356 dp` wide (326 wide / 284 compact). The deck shows cover,
  Now playing pill, title/artist·album, seek slider with local drag state,
  previous/play-pause/next, and the system volume fader with `−`/`+` and `%?`
  unconfirmed state. Tapping the cover opens the album currently playing
  without restarting it. Right side: pill tabs `Albums` / `Favorites` /
  disabled `Artists`, raised Shuffle pill (disabled without genres or on load
  error), and `Recently played` / `Recently added` / `Random` sections in one
  vertical scroll. Each section is a single horizontally scrollable row
  (`_AlbumRow`, 12 dp gap, three cards visible at a time, square covers, active
  cover accent border + 38 dp badge). The controller fetches up to 6 albums per
  section. Favorites keeps the three-column `_AlbumGrid`, refreshes on selection
  and after album close; selecting a Random album re-rolls Random after
  playback starts.
- Album page layout: `SubpageShell` (Back beside title, no left rail) + left
  player panel `520 dp` wide (key `ValueKey('jellyfin-album-progress-card')`,
  cover key `ValueKey('jellyfin-album-cover')`) and right tracklist panel (key
  `ValueKey('jellyfin-album-track-list')`). Player: cover (flexible up to 236
  dp) whose horizontal swipe changes track (left next, right previous; track 1
  blocks previous and the last track wraps to track 1), full-width track title,
  artist, seek slider with drag state, centered previous/play-pause/next
  cluster with heart at left, and `−` / `Mute`/`Unmute` / `+` volume row.
  Tracklist has no heading: a right-aligned `N tracks · M min` summary sits
  above at least 78 dp rows (index, title, active equalizer, duration; active
  row `accentSoft` + accent border). The list auto-scrolls the active row into
  view, centering when below the middle and clamping near the end. The album
  header shows only the album title/year so long names fit; artist and track
  counts stay in the player and list summary. Header wins: album year appended
  when Jellyfin provides it and not already in the name.
- Genre picker: full-screen 2-column overlay via `showHorizonOverlay`; search
  field, five-family cap, disabled sixth card, Save/Cancel footer. Return value
  is the selected `JellyfinGenreSelection` list.
- Streaming quality is persisted as `jellyfin.audioQuality`. Direct omits
  `MaxStreamingBitrate`; bitrate choices set `Container=mp3`, `AudioCodec=mp3`,
  `TranscodingContainer=mp3` and `MaxStreamingBitrate`. A change applies to the
  next album.
- Updates use a non-blocking public GitHub release check (`UpdateService`)
  against `https://api.github.com/repos/kkazakov/cardash-jellyfin-android/releases?per_page=100`;
  drafts/prereleases are ignored, the highest published semver with a trusted
  APK asset (`cardash-jellyfin-<version>.apk`, or another `.apk` asset fallback)
  wins, and download URLs must be
  `https://github.com/kkazakov/cardash-jellyfin-android/releases/download/...`.
  `UpdateBridge.kt` enforces the same host/path before downloading; redirects
  to GitHub's asset CDN are followed by `HttpURLConnection`. It validates the
  package name and versionCode before opening Android's installer. Never install
  silently. Yellow dot on the dashboard Settings button when an update is ready.
- `AlbumArtwork` renders real Jellyfin covers when an image URL is present and a
  deterministic tonal placeholder (FNV-hashed palette + headphones glyph) when
  offline/null, so screenshots and tests need no network.
- `Pressable` excludes child semantics when `semanticLabel` is provided, so
  semantics finders see exactly the label (`Mute`, `Shuffle random albums`,
  `Open settings`, `Back`, etc.). Do not remove that unless every labelled
  control drops its inner text semantics separately.
- Screenshots in `docs/screenshots/` are 1280×800 Flutter widget-test renders
  with the bundled Manrope font, offline `AlbumArtwork` placeholders and forced
  24-hour ribbon formatting. Recapture them from a temporary widget-test harness
  with `FontLoader('Manrope')` plus `MaterialIcons`, then delete the harness so
  `flutter test` stays deterministic.
- `tool/emulator.sh` uses the prepared AVDs when installed; there are currently
  none on this host. ADB screenshots can use `tool/screenshot.sh <name>` on a
  real device.

## 7. Releasing

Remote: `origin` = `git@github.com:kkazakov/cardash-jellyfin-android.git`,
branch `main`. Public releases:
`https://github.com/kkazakov/cardash-jellyfin-android/releases`.

Release checklist:

1. Keep `version:` in `pubspec.yaml` and `appVersion` in
   `lib/core/app_version.dart` identical. Increment the build number
   (`versionCode`), currently `1.2.1+5`.
2. Run `./tool/check.sh` (analyze + format check + tests).
3. Build the universal APK with JDK 21:
   `flutter build apk --release --target-platform android-arm,android-arm64,android-x64`.
4. Copy `build/app/outputs/flutter-apk/app-release.apk` to a temp file named
   `cardash-jellyfin-<version>.apk` (do not commit the APK) and record its
   SHA-256 in `releases/<version>.md` and `releases/README.md`.
5. Update `README.md`, `AGENTS.md`, `docs/IMPLEMENTATION_PLAN.md` and
   screenshots in the same commit. Commit on the feature/main branch and push
   to `origin`; never force-push.
6. Publish the GitHub release with the APK attached:
   `gh release create v<version> cardash-jellyfin-<version>.apk --target <branch> --title "CarDash Jellyfin <version>" --notes-file releases/<version>.md`.
   The asset filename must be `cardash-jellyfin-<version>.apk` so
   `UpdateService` finds it.
7. The release uses the project debug keystore at
   `android/keystore/debug.keystore` (certificate SHA-256
   `C2:8E:5B:0B:E0:F8:27:EE:12:22:B0:62:9F:EE:1C:F2:7E:14:3F:78:95:86:1E:3F:34:15:A6:E5:3A:06:BE:ED`),
   gitignored. Never let Gradle generate a fresh release key and never change
   signing configuration without human confirmation.
8. Optional remote-ADB install (`100.101.102.21:5037`) is best-effort; skip it
   silently when unreachable.

## 8. Release credentials

- Use the authenticated `gh` CLI for GitHub release operations.
- Never commit, print, or paste GitHub tokens or credentials into chat, commit
  messages, logs, release bodies, or shell history.
- Legacy gitignored Gogs credential files may exist locally from earlier
  releases; they are not used by this repository anymore and must not be
  committed or printed.
