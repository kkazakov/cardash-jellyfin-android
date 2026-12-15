# CarDash Jellyfin implementation plan — Mica redesign

_Last updated: 2026-12-15_

## 1. Current product

CarDash Jellyfin is the standalone Flutter/Dart Android Jellyfin music client
extracted from CarDash. The Mica redesign applies the shared CarDash visual
language without reintroducing launcher features:

- **Design system** — Mica **Basalt dark** (`#06090F` canvas) and **Mist light**
  (`#E9EEF5` canvas); Manrope 700 titles / 800 readings with a `1.12×`
  interface text scale and 18 sp caption floor; Mint default accent plus Sky,
  Amber, Rose, Violet and Teal; `LayoutScale` tiers for 1280×800 (standard),
  1280×720 (wide) and 1024×600 (compact); 1.25 dp hairline borders, 14–24 dp
  radii, mica sheen only on touch surfaces; no blur or continuous decorative
  animation.
- **Shared shell** — `SubpageHeader` places a raised **Back** button beside the
  title/subtitle, with the full-width body below and the framed top-right
  `StatusRibbon` (time only; speed/temperature are launcher telemetry and
  intentionally absent). `SubpageShell` frames the Settings Hub, all settings
  details and the album page; there is no left rail or Home tile. The dashboard
  root has no Back button and carries a standalone raised **Settings** button
  with an amber update dot.
- **Split Jellyfin dashboard** — persistent left Now Playing deck (`356 dp`
  wide, raised mica panel): 16 dp artwork frame (tap to open the album currently
  playing), Now playing pill, title/artist·album, seek slider,
  previous/play-pause/next, volume fader with `−`/`+` and `%?` unconfirmed
  state. Right library: pill tabs `Albums` / `Favorites` / disabled `Artists`,
  raised Shuffle pill, and `Recently played` / `Recently added` / `Random`
  sections in one vertical scroll. Each section is a single horizontally
  scrollable row of three-up album cards (12 dp gap, 16 dp cover radius, active
  cover accent border + 38 dp badge); Favorites remains a scrollable
  three-column grid.
- **Split album player** — left player panel (`520 dp`, raised mica panel):
  flexible cover up to 236 dp whose horizontal swipe changes track (left next,
  right previous; track 1 blocks previous and the last track wraps to track 1),
  full-width track title, artist, seek row, favorite heart,
  previous/play-pause/next cluster and `−` / `Mute` / `+` volume row. Right
  panel: right-aligned `N tracks · M min` summary with no heading, and
  full-height 78 dp track rows with active `accentSoft` highlight, equalizer
  mark and duration. The list auto-scrolls the active row into view, centering
  when possible and clamping at the last rows. The album header keeps only the
  album title/year; artist and track counts stay in the player and list summary
  so long titles are not truncated.
- **Settings Hub** — 2×2 raised Mica tiles with corner glyph watermarks opening
  dedicated panels:
  - **General** — Light/Dark/Auto theme cards, Auto schedule pills, six accent
    circles, keep-awake switch and version info.
  - **Jellyfin** — server summary, enabled switch, URL field, Quick Connect code
    (`56 sp`), connect/cancel/retry/check states, Remove pairing.
  - **Playback** — five streaming-quality cards, Random genre chips + Edit,
    playback notification permission.
  - **Updates** — version, GitHub release check, Update and Release page.
- **Full-screen genre picker** — 16 dp inset raised panel with dimmed barrier,
  32 sp title, search field, two-column family cards (16 dp radius), five-family
  cap and Cancel/Save footer. `showHorizonOverlay` provides the shared overlay
  shell.
- **First-run flow** — no saved pairing opens the Settings Hub and automatically
  pushes the Jellyfin detail screen so the URL field is immediately visible;
  successful pairing pops to the dashboard. Quick Connect remains the only
  sign-in path.
- **Offline artwork** — `AlbumArtwork` loads Jellyfin covers when available and
  otherwise renders a deterministic tonal placeholder, keeping tests and
  screenshots network-free.
- **Not included** — launcher Home role, All Apps, app pickers, OBD-II, speed,
  temperature, weather, PIN/security, notification-listener media access.

## 2. Preserved behavior

- Jellyfin 12.2 API contract, Quick Connect state machine, secure token storage,
  backoff on unreachable servers and token invalidation on rejection.
- Media3 1.11.1 foreground playback service, reporter, audio focus handling and
  album queue polling.
- Streaming-quality persistence (`jellyfin.audioQuality`) applying to the next
  album; grouped Random genres capped at five and OR-ed server-side.
- Volume path: `SystemController` settle window, `SystemBridge` fallbacks,
  FYT/Syu MCU bridge, hardware volume keys in `MainActivity`.
- Keep-screen-awake flag through `DisplayController` / `SystemBridge`.
- Android permissions unchanged: `INTERNET`, `FOREGROUND_SERVICE`,
  `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `POST_NOTIFICATIONS`,
  `REQUEST_INSTALL_PACKAGES`.
- Updates now read the public GitHub releases API for
  `kkazakov/cardash-jellyfin-android`; `UpdateBridge` accepts only
  `https://github.com/kkazakov/cardash-jellyfin-android/releases/download/…`
  URLs, follows redirects to GitHub's asset CDN, validates package name and
  versionCode and never installs silently.

## 3. File map

```
lib/core/theme/       app_colors, accent_choice, app_theme, layout_scale,
                      theme_controller, theme_preference
lib/core/widgets/     cockpit_panel, cockpit_button, cockpit_switch,
                      subpage_header, subpage_shell, status_ribbon, overlay_sheet,
                      album_artwork, mini_equalizer, pressable, app_icon
lib/features/jellyfin/  jellyfin_dashboard_controller,
                        jellyfin_dashboard_screen, jellyfin_album_screen,
                        jellyfin_playback_controller, duration_format
lib/features/settings/  settings_hub_screen, general_settings_screen,
                        jellyfin_detail_screen, playback_settings_screen,
                        updates_settings_screen, settings_widgets,
                        jellyfin_controller, jellyfin_genre_dialog,
                        update_controller
lib/features/home/      system_controller (volume-only)
lib/data/               models, services (GitHub update service, Jellyfin,
                        secure store, native bridge), SettingsRepository
android/...             MainActivity, SystemBridge, SyuVolumeBridge,
                        UpdateBridge, Media3 playback service/bridge/reporter
test/                   widget tests, viewport/theme matrices, unit tests,
                        GitHub update parser tests
docs/screenshots/       1280×800 widget-test renders
```

## 4. Verification

- [x] Mica tokens/theme/widgets compiled with `flutter analyze`.
- [x] Widget tests updated for Back-beside-title subpages (no left rail),
      split dashboard/album layouts, Settings Hub and detail panels,
      full-screen genre picker and Jellyfin detail flow.
- [x] Overflow checks at 1280×800, 1280×720 and 1024×600 in light and dark
      themes for dashboard, album, Settings Hub and every settings panel with
      the larger `1.12×` interface text scale and 18 sp caption floor.
- [x] GitHub update-service parser tests.
- [x] `./tool/check.sh` passes; universal release APK `1.2.0+4` built with
      JDK 21 and prepared for GitHub release `v1.2.0`.
- [x] 1.2.1: Now Playing cover opens the active album; Recently played,
      Recently added and Random are single-row horizontal carousels.
      New Jellyfin adaptive launcher icon and startup cover restoration added.
      Universal `1.2.1+5` APK built with JDK 21 and published as GitHub
      release `v1.2.1`.
- [x] README, AGENTS.md, release notes and 1280×800 screenshots refreshed.
