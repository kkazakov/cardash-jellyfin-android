# CarDash Jellyfin

A focused, landscape-only Jellyfin music client for the car, built with Flutter.
The **CarDash Mica** interface is a full-bleed automotive cockpit: cool Basalt
dark and Mist light surfaces, hairline panels, a larger `1.12×` text scale with
an 18 sp caption floor, a framed time-only status ribbon, a split Jellyfin
dashboard with a persistent Now Playing deck and single-row scrollable library,
two-pane album player, a four-tile Settings Hub, and a raised **Back** button
beside every subpage title with full-width content below.

CarDash Jellyfin is the standalone Jellyfin half of the CarDash launcher. It
keeps the dashboard, album page, Quick Connect pairing, genre grouping,
streaming-quality choice and Media3 background playback, and drops the launcher,
OBD-II, speed, weather, notification-listener, apps and PIN features.

<p align="center">
  <em>Designed for 1280×800, 1280×720 and 1024×600 landscape car tablets.
  Android 10 or newer.</em>
</p>

## Download

- [GitHub releases](https://github.com/kkazakov/cardash-jellyfin-android/releases) — universal APK attached to each release
- [GitHub repository](https://github.com/kkazakov/cardash-jellyfin-android) — source code and issue tracker
- Latest: `cardash-jellyfin-1.2.0.apk` (see [releases/README.md](releases/README.md))

Each release attaches `cardash-jellyfin-<version>.apk`. The in-app updater
checks the public GitHub releases API without blocking the dashboard and hands
the APK to Android's package installer; installation is never silent.

## Screenshots

| Dashboard — split Now Playing + single-row library | Album — player + tracklist |
|---|---|
| ![Jellyfin dashboard](docs/screenshots/jellyfin-dashboard.png) | ![Jellyfin album page](docs/screenshots/jellyfin-album.png) |

### Settings Hub and Detail Panels

| Settings Hub | General — theme, accent, display |
|---|---|
| ![Settings hub](docs/screenshots/settings-hub.png) | ![General settings](docs/screenshots/settings-general.png) |

| Jellyfin — light theme | Playback — quality, genres, notifications |
|---|---|
| ![Jellyfin server settings](docs/screenshots/settings-jellyfin.png) | ![Playback settings](docs/screenshots/settings-playback.png) |

| Updates | Random genres picker overlay |
|---|---|
| ![Updates settings](docs/screenshots/settings-updates.png) | ![Random genres picker](docs/screenshots/jellyfin-genres.png) |

Screenshots are rendered from the widget-test harness at 1280×800 with the
app's Manrope font, forced 24-hour ribbon formatting and offline placeholder
artwork. The Mica 1.2.0 pass refreshes the whole gallery.

## Features

- **Split Jellyfin dashboard** — a persistent Now Playing deck (tap the cover to
  open the album currently playing, plus active frame, now-playing pill,
  title/artist·album, seek slider, previous / play-pause / next, and the system
  volume fader with `−`/`+` and `%?` when a car unit has not confirmed the
  write) beside a single-row scrollable library. The `Albums` tab shows
  **Recently played**, **Recently added** and **Random** as three horizontally
  scrollable rows in one vertical scroll; **Favorites** is a scrollable grid;
  **Artists** is shown disabled for a later release. A raised **Shuffle** pill
  re-rolls Random.
- **Split album player** — left panel with cover, full-width track title,
  artist, seekable progress with elapsed/total time, favorite heart, large
  previous / play-pause / next transport and `−` / `Mute` / `+` volume controls.
  Swiping the cover left/right changes to the next/previous track; track 1
  cannot go back and the last track wraps to track 1. Right panel with the
  full-height track list and a right-aligned `N tracks · M min` summary (no
  Tracks heading); the active row is highlighted and the list auto-scrolls to
  keep it visible, centering when possible and clamping at the ends. The header
  shows only the album title and year (artist and count stay in the player and
  list summary), so long titles fit. The album year is appended when Jellyfin
  provides it.
- **Mica shell** — every subpage (Settings Hub, settings details and album page)
  places a raised **Back** button beside the title with full-width content below
  and no left rail. A slim framed top-right status ribbon (time only) replaces
  the old spine, and the dashboard root carries a standalone raised **Settings**
  button with an amber update dot. Page headers, tiles, inputs, switches and
  overlays use 1.25 dp hairlines, 14–24 dp radii and a soft mica sheen only on
  touch surfaces.
- **Settings Hub** — four giant tiles opening dedicated large-control panels:
  - **General** — Light / Dark / Auto theme cards with editable night window
    pills, six accent circles (Mint, Sky, Amber, Rose, Violet, Teal), the
    keep-screen-awake switch, and app version information.
  - **Jellyfin** — server summary, enabled switch, server URL field, Quick
    Connect code at `56 sp`, cancel/retry/check actions and Remove pairing.
  - **Playback** — five streaming-quality cards, Random genre chips with an Edit
    button opening the full-screen two-column picker, and Android playback
    notification permission status.
  - **Updates** — version, non-blocking GitHub release check, Update button and
    Release page link.
- **Full-screen overlays** — the Random genres picker is a 16 dp inset panel on
  a dimmed barrier with a large search field, two-column family cards, five
  selection cap and Cancel/Save footer.
- **First-run setup** — with no saved pairing the app opens the Settings Hub and
  automatically opens the Jellyfin detail screen so the server URL field is
  immediately visible. Pairing uses Quick Connect only; the access token stays
  in Android Keystore-backed storage and is reused on later starts. A rejected
  token is cleared and offers **Pair again**; an unreachable server keeps the
  token and retries with 5–60 s backoff.
- **Playback** — Media3/ExoPlayer in a foreground `mediaPlayback` service with
  a media notification when allowed, audio-focus pause/resume/duck handling and
  Jellyfin playback reporting. Playback continues while the app is
  backgrounded.
- **Streaming quality** — Direct (default) or 320/256/192/128 kbps MP3
  transcoding. The choice applies to the next album.
- **Random genres** — up to five grouped families (Metal, Rock, Jazz, Pop, Folk
  and so on); raw server tags are grouped into families.
- **Themes and accents** — Mica **Basalt dark** (`#06090F` canvas) and **Mist
  light** (`#E9EEF5` canvas) with Mint default and Sky, Amber, Rose, Violet or
  Teal accents. Larger `1.12×` interface typography with an 18 sp caption floor
  keeps labels readable at dashboard distance. Automatic mode follows a
  configurable night window.
- **Keep the screen on** — a General switch, on by default; it only applies
  while this window is visible, never as a wake lock.
- **Volume** — the full CarDash volume path, including the FYT/Syu MCU bridge,
  absolute write + `FLAG_SHOW_UI` retry + relative-step fallback, the 1.6 s
  settle window and hardware volume-key handling.
- **Update check** — non-blocking public GitHub release check. **Update**
  downloads the APK and opens Android's installer; installation always needs
  user confirmation.
- **Landscape, Android 10+** — no accounts, no telemetry, no notification
  content scanning.

## Requirements

- Flutter 3.47.8 / Dart 3.13.7 (or a compatible newer stable release)
- Android SDK 36, build-tools 36
- **JDK 21** for Gradle
- Android 10 (API 29) or newer landscape device/emulator
- A Jellyfin 12.x server and account

The Android application ID is `com.wasp.cardash_jellyfin`.

```bash
export JAVA_HOME="$HOME/.local/cardash-toolchain/jdk-21.0.13.1+2"
export ANDROID_HOME="$HOME/.local/cardash-toolchain/android-sdk"
export PUB_CACHE="$PWD/.toolchain/pub-cache"
export GRADLE_USER_HOME="$PWD/.toolchain/gradle"
export PATH="$HOME/.local/cardash-toolchain/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
```

Older machines with `/tmp/cardash-tools` installed can point `JAVA_HOME`,
`ANDROID_HOME` and `PATH` there instead.

## Quick start

```bash
flutter pub get
./tool/check.sh

flutter build apk --debug
./tool/install.sh debug
```

The first launch opens the Settings Hub and jumps straight to the Jellyfin
detail screen. Enter the server URL (`https://host`, `host:port` or a path such
as `https://host/jellyfin`), press **Connect**, then enter the Quick Connect
code in Jellyfin and approve it. The dashboard opens once the token is saved.

## Using CarDash Jellyfin

| Action | Result |
|---|---|
| First launch | Settings Hub with the Jellyfin detail screen open and the URL field visible |
| Jellyfin detail → Connect | Request a Quick Connect code |
| Quick Connect code | Approve the device in Jellyfin; the app polls until it is accepted |
| Dashboard album card | Play the album and open its track list |
| Dashboard album row | Swipe horizontally to browse the remaining albums |
| Dashboard Now Playing cover | Open the album currently playing |
| Dashboard → Favorites | Browse favorited albums |
| Dashboard → Shuffle | Re-roll the Random section (needs selected genres) |
| Dashboard Now Playing deck | Seek, play/pause, previous/next and adjust system volume |
| Album page heart | Add or remove the album from Jellyfin favorites |
| Album page slider | Seek; elapsed / total time is shown beside it |
| Album page − / Mute / + | Control the same media stream as the hardware keys |
| Album page Back | Returns to the dashboard; there is no Home tile or left rail |
| Dashboard Settings button | Open the Settings Hub |
| Settings Hub → General | Theme, night window, accent color, keep screen awake |
| Settings Hub → Jellyfin | Server status, URL, Quick Connect and Remove pairing |
| Settings Hub → Playback | Streaming quality, Random genres, playback notifications |
| Settings Hub → Updates | Check, then Update to download and install |
| Genre picker | Search and choose up to five families for the Random section |

The Android status and navigation bars stay visible; the app is not fullscreen.

## Settings

**General**
- Light / Dark / Auto theme cards; when Auto is active, Dark and Light start
  time pills open the system time picker (default dark from 19:00, light from
  07:00).
- Accent: Mint (default), Sky, Amber, Rose, Violet or Teal.
- Keep screen awake: keep the display on while CarDash Jellyfin is in front, on
  by default.

**Jellyfin**
- One switch enables the integration. While it is off, the app never contacts a
  Jellyfin server.
- When enabled and not connected, enter the server URL and press **Connect**.
- Without a saved pairing the panel shows a **Quick Connect** code. Open
  Jellyfin, choose Quick Connect, enter the code and approve it there.
- A saved pairing is reused; the panel shows the server name and signed-in user.
  **Check now** validates it; **Remove pairing** clears it and turns the switch
  off.
- A rejected token turns the switch off, clears the token and offers **Pair
  again**. An unreachable server keeps the token and retries automatically.

**Playback**
- **Streaming quality**: Direct (default) or 320/256/192/128 kbps MP3. Applies
  to the next album.
- **Random genres**: up to five grouped families; Edit opens the full-screen
  picker. Without a selection the dashboard hides the Random row and asks you
  to choose genres here.
- **Playback notifications**: request Android 13+ notification permission.
  Denying it only hides the notification, not playback.

**Updates**
- Non-blocking check against the public GitHub releases.
- Shows current/latest version; Update downloads the APK from the release asset
  and opens Android's installer. Android confirms the install and may ask to
  allow unknown-app installs once. No silent installation.

## Architecture

```
lib/
  core/        Mica tokens, LayoutScale, theme controller, keep-awake,
               shared widgets (CockpitPanel/Button/Switch, SubpageHeader,
               SubpageShell, StatusRibbon, AlbumArtwork, MiniEqualizer, overlay)
  data/        Jellyfin models/services, SettingsRepository (single source of truth),
               GitHub UpdateService
  features/
    jellyfin/  split dashboard + controller, split album player, playback
               controller, duration formatter
    home/      volume-only SystemController
    settings/  Settings Hub, General, Jellyfin, Playback, Updates panels,
               genre overlay, JellyfinController, UpdateController
android/...    MainActivity, SystemBridge + SyuVolumeBridge, UpdateBridge,
               JellyfinPlaybackService/Bridge/Reporter
tool/          check, install, emulator, screenshot helpers
docs/          implementation plan and 1280×800 screenshots
```

- Flutter owns all UI. Kotlin exposes media volume, the keep-awake flag, the
  GitHub update installer/URL opener and the Media3 playback service over
  method channels.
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
- The dashboard uses a persistent Now Playing deck (`JellyfinPlaybackController`
  + volume-only `SystemController`) and single-row horizontally scrollable album
  rows; the album page uses a split player/tracklist layout. Both are
  overflow-free at 1280×800, 1280×720 and 1024×600 in light and dark themes.

## Testing

```bash
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
./tool/check.sh
```

The widget tests cover the Jellyfin Quick Connect state machine, the 12.2
request contract, genre grouping, dashboard/album split layouts at all three
viewport tiers in both themes, favorites, playback queue/state mapping,
streaming-quality persistence, the Settings Hub and every detail panel, the
full-screen genre picker, theme/accent persistence, keep-awake and the volume
settle logic, the GitHub update-service parser, plus the Impeller manifest
placement check.

## Release

`./tool/check.sh` must pass before every release. Version discipline:

- `pubspec.yaml` `version:` (including the build number) is the source of truth.
- `lib/core/app_version.dart` must equal the version part.
- Increment `versionCode` for every release.

```bash
export JAVA_HOME="$HOME/.local/cardash-toolchain/jdk-21.0.13.1+2"
export ANDROID_HOME="$HOME/.local/cardash-toolchain/android-sdk"
export PUB_CACHE="$PWD/.toolchain/pub-cache"
export GRADLE_USER_HOME="$PWD/.toolchain/gradle"
export PATH="$HOME/.local/cardash-toolchain/flutter/bin:$JAVA_HOME/bin:$PATH"

flutter build apk --release \
  --target-platform android-arm,android-arm64,android-x64
cp build/app/outputs/flutter-apk/app-release.apk \
  /tmp/cardash-jellyfin-1.2.0.apk
sha256sum /tmp/cardash-jellyfin-1.2.0.apk
gh release create v1.2.0 /tmp/cardash-jellyfin-1.2.0.apk \
  --target main --title "CarDash Jellyfin 1.2.0" \
  --notes-file releases/1.2.0.md
```

The APK is attached to the GitHub release as
`cardash-jellyfin-<version>.apk` (do not commit new APKs). The release uses the
project debug keystore at `android/keystore/debug.keystore` (gitignored) so
in-place updates keep the same signature. The in-app updater reads the GitHub
releases API and expects that asset name.
