# CarDash Jellyfin

A focused, landscape-only Jellyfin music client for the car, built with Flutter.

CarDash Jellyfin is the standalone Jellyfin half of the CarDash launcher. It
keeps the dashboard, album page, Quick Connect pairing, genre grouping,
streaming-quality choice and Media3 background playback, and drops the launcher,
OBD-II, speed, weather, notification-listener and PIN features. If no server is
paired, the app opens on Settings with the Jellyfin URL field already visible.

<p align="center">
  <em>Designed for 1280×800, 1280×720 and 1024×600 landscape car tablets.
  Android 10 or newer.</em>
</p>

## Download

- [Gogs release page](https://git.krasi.net/kkazakov/cardash-jellyfin/releases)
- [cardash-jellyfin-1.0.0.apk](releases/cardash-jellyfin-1.0.0.apk) — universal Android release
- SHA-256 and build details: [releases/README.md](releases/README.md)

Gogs limits release attachments to 32 MB, so the universal APK is linked
directly from the repository.

## Screenshots

| Dashboard | Album page |
|---|---|
| ![Jellyfin dashboard](docs/screenshots/jellyfin-dashboard.png) | ![Jellyfin album page](docs/screenshots/jellyfin-album.png) |

[1024×600 dashboard](docs/screenshots/jellyfin-dashboard-1024.png) ·
[1024×600 album page](docs/screenshots/jellyfin-album-1024.png)

The dashboard and album layouts are carried over from CarDash. New captures of
this build are pending an emulator; the shared widget tests cover both layouts.

## Features

- **First-run setup** — with no saved pairing the app opens Settings, turns the
  Jellyfin switch on and shows the server URL field. After Quick Connect
  approval it opens the dashboard.
- **Dashboard** — **Recently played** (derived from played tracks across your
  Jellyfin devices), **Recently added** and **Random** album rows, six cards
  when they fit and five otherwise. A **Favorites** tab shows the server-side
  favorites in a scrollable grid; **Artists** is shown disabled for a later
  release. Selecting a Random album re-rolls the row.
- **Album page** — cover, a seekable progress slider with elapsed/total time,
  large previous / play-pause / next transport, a favorite heart and separate
  volume −/Mute/+ buttons above the track list. The album year is appended when
  Jellyfin provides it.
- **Jellyfin pairing** — Quick Connect is the only sign-in path. The access
  token stays in Android Keystore-backed storage and is reused on later starts.
  A rejected token is cleared and offers **Pair again**; an unreachable server
  keeps the token and retries with 5–60 s backoff.
- **Playback** — Media3/ExoPlayer in a foreground `mediaPlayback` service with
  a media notification when allowed, audio-focus pause/resume/duck handling and
  Jellyfin playback reporting. Playback continues while the app is
  backgrounded.
- **Streaming quality** — Direct (default) or 320/256/192/128 kbps MP3
  transcoding. The choice applies to the next album.
- **Random genres** — up to five grouped families (Metal, Rock, Jazz, Pop, Folk
  and so on); raw server tags are grouped into families.
- **Themes** — Light / Dark / Automatic with a configurable night window and six
  accent colors.
- **Keep the screen on** — a Settings switch, on by default; it only applies
  while this window is visible, never as a wake lock.
- **Volume** — the full CarDash volume path, including the FYT/Syu MCU bridge,
  absolute write + `FLAG_SHOW_UI` retry + relative-step fallback, the 1.6 s
  settle window and hardware volume-key handling.
- **Update check** — non-blocking public Gogs release check. **Update**
  downloads the APK and opens Android's installer; installation always needs
  user confirmation.
- **Landscape, immersive, Android 10+** — no accounts, no telemetry, no
  notification-content scanning.

## Requirements

- Flutter 3.47.8 / Dart 3.13.7 (or a compatible newer stable release)
- Android SDK 36, build-tools 36
- **JDK 21** for Gradle
- Android 10 (API 29) or newer landscape device/emulator
- A Jellyfin 12.x server and account

The Android application ID is `com.wasp.cardash_jellyfin`.

```bash
export JAVA_HOME=/tmp/cardash-tools/jdk-21.0.13+9
export ANDROID_HOME=/tmp/cardash-tools/android-sdk
export PUB_CACHE="$PWD/.toolchain/pub-cache"
export GRADLE_USER_HOME="$PWD/.toolchain/gradle"
export PATH="/tmp/cardash-tools/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
```

## Quick start

```bash
flutter pub get
./tool/check.sh

flutter build apk --debug
./tool/install.sh debug
```

The first launch opens Settings. Enter the server URL (`https://host`,
`host:port` or a path such as `https://host/jellyfin`), press **Connect**, then
enter the Quick Connect code in Jellyfin and approve it. The dashboard opens
once the token is saved.

## Using CarDash Jellyfin

| Action | Result |
|---|---|
| First launch | Settings with the Jellyfin URL field visible |
| Settings → Jellyfin → Connect | Request a Quick Connect code |
| Quick Connect code | Approve the device in Jellyfin; the app polls until it is accepted |
| Dashboard → album | Start the album and open its track list |
| Dashboard → Favorites | Browse favorited albums |
| Album page heart | Add or remove the album from Jellyfin favorites |
| Album page slider | Seek; elapsed / total time is shown beside it |
| Volume − / Mute / + | Control the same media stream as the hardware keys |
| Status strip | Time; the album page also has a Home button back to the dashboard |
| Dashboard back button | Leaves the app (the dashboard is the root route) |
| Settings → Theme / Accent | Light, Dark or Auto; six accent colors |
| Settings → Prevent CarDash Jellyfin from sleeping | Keep the display on or use the system timeout |
| Settings → Updates | Check, then Update to download and install |
| Random genre picker | Choose up to five families for the Random row |

The app hides the Android status and navigation bars while it is in the
foreground. Swipe from an edge to reveal them temporarily.

## Settings

**General**
- Light / Dark / Auto theme.
- Accent: Green, Blue, Amber, Rose, Violet or Teal.
- Automatic night window (default dark from 19:00, light from 07:00).
- Prevent CarDash Jellyfin from sleeping: keep the display on, on by default.

**Jellyfin**
- One switch enables the integration. While it is off, the app never contacts a
  Jellyfin server.
- When enabled and not connected, enter the server URL and press **Connect**.
- Without a saved pairing the card shows a **Quick Connect** code. Open
  Jellyfin, choose Quick Connect, enter the code and approve it there.
- A saved pairing is reused; the card shows the server name and signed-in user.
  **Remove pairing** clears it and turns the switch off.
- A rejected token turns the switch off, clears the token and offers
  **Pair again**. An unreachable server keeps the token and retries.
- **Random genres**: choose up to five grouped families. Without a selection the
  dashboard hides the Random row and asks you to choose genres in Settings.
- **Streaming quality**: Direct (default) or 320/256/192/128 kbps MP3.
- **Playback notifications**: request Android 13+ notification permission.
  Denying it only hides the notification, not playback.

**Updates**
- Non-blocking check against the public Gogs releases.
- Shows current/latest version; Update downloads the APK and opens Android's
  installer. Android confirms the install and may ask to allow unknown-app
  installs once. No silent installation.

## Architecture

```
lib/
  core/        design tokens, theme controller, keep-awake, icons, widgets
  data/        Jellyfin models/services, SettingsRepository (single source of truth)
  features/
    jellyfin/  dashboard, album page, playback controller, status strip
    home/      volume-only SystemController
    settings/  trimmed Settings, Jellyfin card, genre dialog, update controller
android/...    MainActivity, SystemBridge + SyuVolumeBridge, UpdateBridge,
               JellyfinPlaybackService/Bridge/Reporter
tool/          check, install, emulator, screenshot, Gogs release helpers
docs/          implementation plan, design notes and screenshots
```

- Flutter owns all UI. Kotlin exposes media volume, the keep-awake flag, the
  update installer/URL opener and the Media3 playback service over method
  channels.
- `SettingsRepository` is the only persistence path. Controllers are
  `ChangeNotifier`s injected with `provider`.
- The Jellyfin access token lives only in secure storage under
  `jellyfin.accessToken`; it is never logged or put in a URL. The native player
  receives it in memory and sends it as an `Authorization` header.
- Jellyfin 12.2 API contract: `/Items?userId=…` (no `/Users/{userId}/Items`),
  `/Genres` needs a music-view `parentId`, pipe-delimited `genres`,
  `/Items/Latest` returns a bare array, and auth is the `MediaBrowser Client=…,
  Device=…, DeviceId=…, Version=…, Token=…` header. Recently played is derived
  from played Audio tracks deduped by `AlbumId`. Streams use
  `/Audio/{id}/universal`; favorites use `/UserFavoriteItems/{itemId}`.

## Testing

```bash
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
./tool/check.sh
```

The 71 tests cover the Jellyfin Quick Connect state machine, the 12.2 request
contract, genre grouping, the dashboard and album widget states, favorites,
playback queue/state mapping, streaming-quality persistence, the settings card,
the trimmed Settings sections, theme/accent persistence, keep-awake and the
volume settle logic, plus the Impeller manifest placement check.

## Release

`./tool/check.sh` must pass before every release. Version discipline:

- `pubspec.yaml` `version:` (including the build number) is the source of truth.
- `lib/core/app_version.dart` must equal the version part.
- Increment `versionCode` for every release.

```bash
JAVA_HOME=/tmp/cardash-tools/jdk-21.0.13+9 \
  flutter build apk --release \
  --target-platform android-arm,android-arm64,android-x64
cp build/app/outputs/flutter-apk/app-release.apk \
  releases/cardash-jellyfin-1.0.0.apk
sha256sum releases/cardash-jellyfin-1.0.0.apk > \
  releases/cardash-jellyfin-1.0.0.apk.sha256
```

The release uses the project debug keystore at `android/keystore/debug.keystore`
(gitignored) so in-place updates keep the same signature. Publish with
`GOGS_REPO=kkazakov/cardash-jellyfin ./tool/gogs_release.sh v1.0.0 "CarDash
Jellyfin 1.0.0" releases/1.0.0.md`. Credentials stay in gitignored local files
and are never printed or committed.
