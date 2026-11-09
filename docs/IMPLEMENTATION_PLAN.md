# Implementation plan: extract Jellyfin into the standalone "CarDash Jellyfin" app

> Status: **plan approved — awaiting user "Go" to implement.**
> Source: `/projects/car-interface-android` (CarDash launcher, v1.2.10, commit `9104afd`).
> Target: `/projects/cardash-jellyfin` → repo `https://git.krasi.net/kkazakov/cardash-jellyfin.git` (exists, empty).
> Principle: design and behavior identical to the current implementation; nothing in the source project is modified. Removing Jellyfin from the launcher is a later, separate step.

---

## A. Decisions (defaults marked ✅ — answer any of A1–A9 or say "Go" to accept all)

1. **App identity** — package `com.wasp.cardash_jellyfin`, app label **"CarDash Jellyfin"**, Dart package name `cardash_jellyfin`, MethodChannels `com.wasp.cardash_jellyfin/...`, Jellyfin auth header `Client="CarDash Jellyfin"` / `Device="CarDash Jellyfin"` ✅
2. **Version lineage** — new repo starts at **1.0.0+1** (not 1.2.11); APKs named `cardash-jellyfin-<version>.apk` ✅
3. **Status strip** — time + Home button only, same container/style (speed/temperature are OBD/GPS/weather — launcher-only; permanent `--` placeholders rejected as broken-looking; porting telemetry rejected as scope creep) ✅
4. **Home/Back semantics at root** — dashboard is the first route: Home button hidden on the dashboard itself (kept on the album page, pops to dashboard); the 83px back button on the dashboard root exits the app ✅
5. **Settings scope** — trimmed Settings screen: General (Theme selector, Accent, auto dark/light times, keep-awake row) + Jellyfin card (verbatim: switch, URL, Quick Connect code, genres, streaming quality, playback-notifications row) + Updates card (in-app update → new repo). Dropped: Home buttons/role, Media "now playing" access, OBD-II, Speed, Temperature, PIN/Security ✅
6. **First run** — app boots: if Jellyfin configured → dashboard; otherwise → Settings screen with the Jellyfin card, switch auto-enabled so the URL field is visible immediately (URL → Connect → Quick Connect code → poll). Pairing state machine verbatim ✅
7. **Volume on the album page** — keep the full volume path **including `SyuVolumeBridge`**, the settle-window/unconfirmed logic in `SystemController`, and hardware volume-key handling in `MainActivity`. `SystemController` trimmed to volume-only (no battery/wifi/music polling, no diagnostics) ✅
8. **Signing** — reuse the same project debug keystore (copied to gitignored `android/keystore/debug.keystore`, SHA-256 `C2:8E:5B:0B:E0:F8:27:EE:12:22:B0:62:9F:EE:1C:F2:7E:14:3F:78:95:86:1E:3F:34:15:A6:E5:3A:06:BE:ED`) so signing and in-place updates behave identically ✅
9. **Random row** — keep current adaptive 5/6 behavior (server asked for 6, rendered when ≥160px wide) — design parity ✅ (force exactly 5 only on request)

---

## B. Target repository layout

```
cardash-jellyfin/
├── AGENTS.md                  # adapted "CarDash Jellyfin" agent guide (same conventions)
├── README.md                  # mirrors source README structure (download/screenshots/features/settings/architecture/testing/release)
├── implementation.md          # this plan (moves to docs/IMPLEMENTATION_PLAN.md at M1)
├── pubspec.yaml               # name: cardash_jellyfin, version: 1.0.0+1, deps minus crypto
├── analysis_options.yaml, .gitignore, .metadata   # copied from source
├── android/                   # skeleton from `flutter create`, then adapted (section C)
├── assets/{icons/,fonts/Manrope-wght.ttf}         # copied verbatim
├── lib/
│   ├── main.dart, app.dart    # slim bootstrap: landscape/immersive, Theme, Display(keep-awake),
│   │                          # JellyfinController, JellyfinLibraryService, JellyfinPlaybackController,
│   │                          # SystemController(volume); home = dashboard-or-setup gate
│   ├── core/app_version.dart  # '1.0.0'          core/app_identity.dart  # 'com.wasp.cardash_jellyfin'
│   ├── core/theme/…           # app_colors, app_theme, accent_choice, theme_preference, theme_controller — VERBATIM
│   ├── core/widgets/…         # app_icon, pressable, surface_card — VERBATIM; display_controller — VERBATIM
│   ├── data/models/           # jellyfin_library, jellyfin_models, jellyfin_playback, media_playback, system_status — VERBATIM (rebranded strings only)
│   ├── data/services/         # jellyfin_service, jellyfin_library_service, jellyfin_genre_catalog,
│   │                          # jellyfin_playback_platform, jellyfin_playback_bridge, secure_store — VERBATIM
│   │                          #   (channel name + Client/Device strings rebranded)
│   │                          # native_bridge — TRIMMED interface {getVolume, setVolume, setKeepScreenOn}
│   │                          # update_service — ADAPTED to kkazakov/cardash-jellyfin + cardash-jellyfin-<v>.apk
│   ├── data/repositories/settings_repository.dart  # TRIMMED: theme/accent/night-window/keepScreenOn +
│   │                          #   all jellyfin keys verbatim; slots/obd/weather/telemetry keys removed
│   ├── features/jellyfin/     # dashboard screen+controller, album screen, playback controller,
│   │   │                      # widgets/jellyfin_back_button.dart — VERBATIM (Home/back per A4)
│   │   └── widgets/jellyfin_status_strip.dart      # ADAPTED: time + Home (per A3)
│   ├── features/settings/     # jellyfin_controller, jellyfin_settings_card, jellyfin_genre_dialog,
│   │   │                      # settings_widgets, update_controller — VERBATIM ("CarDash" copy → "CarDash Jellyfin")
│   │   └── settings_screen.dart   # REBUILT from same scaffolding (_SectionTitle/SurfaceCard/header):
│   │                          #   General (theme/accent/times/keep-awake) · Jellyfin · Updates · version footer
│   └── features/home/system_controller.dart        # ADAPTED: volume-only (settle logic intact)
├── test/                      # carried: jellyfin_*_test.dart (9), jellyfin_fakes.dart (trimmed), media_playback_test,
│                              # theme_controller_test, display_controller_test, system_controller_test (trimmed),
│                              # manifest_impeller_test (enforces Impeller flag placement), settings_screen_test (adapted)
├── tool/                      # check.sh (verbatim), install.sh (adapted: new package, no HOME role),
│                              # emulator.sh, screenshot.sh (verbatim), gogs_release.sh (default GOGS_REPO=kkazakov/cardash-jellyfin)
└── releases/README.md         # first entry 1.0.0
```

---

## C. Android side

- **Gradle** — copied from source: AGP 9.1.0, Gradle 9.3.1, Kotlin 2.4.0 (root only), minSdk 29, compile/targetSdk 36, JDK 17 targets, `media3-exoplayer`/`media3-session` 1.11.1, debug-keystore signing pattern, `namespace`/`applicationId` = `com.wasp.cardash_jellyfin`. No Kotlin plugin in the app module (AGP built-in Kotlin; `android.builtInKotlin=false`, `android.newDsl=false` preserved).
- **Manifest** — `INTERNET`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `POST_NOTIFICATIONS`, `REQUEST_INSTALL_PACKAGES` + FileProvider (Updates card), `ACCESS_NETWORK_STATE` only if the trimmed SystemBridge keeps it. **`io.flutter.embedding.android.EnableImpeller=false` in `<application>`** (never under `<activity>` — enforced by `test/manifest_impeller_test.dart`). Activity: `sensorLandscape`, MAIN+LAUNCHER only — no HOME category, no QUERY_ALL_PACKAGES, no Bluetooth/location, no notification-listener service.
- **Kotlin** — `JellyfinPlaybackService.kt`, `JellyfinPlaybackBridge.kt`, `JellyfinPlaybackReporter.kt`, `SyuVolumeBridge.kt` verbatim (package renamed; `MainActivity::class.java` session intent intact); `SystemBridge.kt` trimmed to `getVolume`/`setVolume`/`setKeepScreenOn` (+Syu); `MainActivity.kt` = jellyfin + system bridges, hardware volume-key handling (`isVolumeFixed` passthrough), permission forwarding (requestCode 4712). Dropped: Launcher/Telemetry/Media bridges, ObdService, CardashNotificationListener.
- **Resources** — `values/strings.xml` (`jellyfin_playback_channel`), `drawable/ic_jellyfin_playback.xml`, launch background/colors/styles, launcher mipmaps (regenerated by `flutter create`).
- **Signing** — `android/app/build.gradle.kts` keeps the `projectDebugKeystore` pattern: release uses the debug signing config pointing at `android/keystore/debug.keystore` (gitignored, copied from the source project, storePass `android`, alias `androiddebugkey`).

---

## D. Milestones

1. **Scaffold** — `flutter create --platforms android --org com.wasp --project-name cardash_jellyfin .` (SDK `/tmp/cardash-tools/flutter`, analytics suppressed), `git init`, remote `origin`, `.gitignore` (build/, .dart_tool/, keystore, credentials, `.toolchain/`), pubspec (drop `crypto`), copy `tool/` + docs skeleton, copy keystore + Gogs credential files into gitignored `android/keystore/`.
2. **Dart core** — copy theme/core/models/services per table B; trim `settings_repository.dart` and `native_bridge.dart`; rebrand strings (`app_version`, `app_identity`, auth headers `Client=`/`Device=`, "CarDash" UI copy → "CarDash Jellyfin", `deviceId` fallback).
3. **Jellyfin feature** — copy dashboard/album/playback/settings-card/genre-dialog verbatim; adapt status strip (A3) and root navigation (A4).
4. **Bootstrap** — slim `main.dart`/`app.dart` (landscape + immersiveSticky, provider tree: Theme/Display/Jellyfin/Library/Playback/System-volume); first-run gate (A6); trimmed Settings screen.
5. **Android** — manifest, gradle, Kotlin per section C.
6. **Tests** — port + trim fakes; all green via `./tool/check.sh` (`flutter analyze`, `dart format --output=none --set-exit-if-changed lib test`, `flutter test`).
7. **Design parity** — best-effort screenshot diff: install source `releases/cardash-android-1.2.10.apk` and the new APK on an emulator and compare the unpaired Settings/Jellyfin screens (dashboard parity guaranteed by verbatim code + widget tests; full pairing needs a reachable Jellyfin server).
8. **Release 1.0.0** — version bump discipline (`pubspec.yaml version:` == `lib/core/app_version.dart` == `appVersion`, versionCode increments), `./tool/check.sh`, universal release APK (`flutter build apk --release --target-platform android-arm,android-arm64,android-x64`, JDK 21), `releases/cardash-jellyfin-1.0.0.apk` + `.sha256` + README entry, Conventional Commit, `git push origin main`, publish Gogs release via `tool/gogs_release.sh` (`GOGS_REPO=kkazakov/cardash-jellyfin`; credentials from gitignored files), optional remote-ADB install (silently skipped when `100.101.102.21:5037` unreachable).

---

## E. Conventions carried over (AGENTS.md principles, unchanged)

- `context.colors` / `AppTheme` tokens only; no hard-coded widget colors.
- Sentence-case, short functional copy.
- Controllers are `ChangeNotifier`s consumed with `provider`; no business logic in widgets.
- Platform boundaries behind interfaces (`JellyfinPlaybackPlatform`, trimmed system platform) with test fakes.
- `SettingsRepository` is the SSOT; token only in secure storage (`jellyfin.accessToken`), never in URLs/logs.
- `./tool/check.sh` gate before every commit; `dart format lib test`; Conventional Commits; push after every commit.
- AGENTS.md / README.md / docs updated in the same commit as any behavior change.
- No Impeller key under `<activity>`; keep it in `<application>`.
- Token never cleared on network errors (offline = retry with 5–60s backoff); rejected token → disable + clear + "Pair again".
- Jellyfin 12.2 API contract: `/Items?userId=…` (no `/Users/{userId}/Items`), `/Genres` needs music-view `parentId`, pipe-delimited `genres`, `/Items/Latest` bare array, `Authorization: MediaBrowser Client=…, Device=…, DeviceId=…, Version=…, Token=…` header only (no `X-Emby-Token`/`api_key`); recently-played derived from played Audio tracks deduped by `AlbumId` capped at 6; stream URLs `/Audio/{id}/universal` with auth header in the native data source; favorites via `/UserFavoriteItems/{itemId}`.
- Media3 1.11.1 foreground `mediaPlayback` service; focus policy (permanent loss pauses + abandons, transient resumes on gain, duck to 0.2); `POST_NOTIFICATIONS` optional.
- Volume: Syu MCU path first, absolute write + `FLAG_SHOW_UI` retry + relative-step fallback; 1.6s settle window; never snap an unconfirmed write back.
- Release pipeline: debug-keystore signing, universal APK linked from repo raw path (Gogs 32MB attachment cap), web-form Gogs release publishing, credentials never printed/committed.
- Boundaries: no embedded third-party UI, no wake locks (window flag only), no silent installs, INTERNET only for the user-configured Jellyfin server and the public release check, no notification content scanning.

---

## F. Environment notes (this machine)

- Flutter 3.47.8 / Dart 3.13.7 at `/tmp/cardash-tools/flutter`; android-sdk at `/tmp/cardash-tools/android-sdk` (no emulator/system-images installed); JDK 21 at `/tmp/cardash-tools/jdk-21.0.13+9`.
- `$HOME/.pub-cache` and `$HOME/.gradle` are read-only under the file sandbox → builds set `PUB_CACHE` and `GRADLE_USER_HOME` into a gitignored `.toolchain/` inside the repo; `FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true`; `android/local.properties` points to the `/tmp/cardash-tools` paths (same as source).
- No AVDs here; emulator verification requires `sdkmanager` downloads (~2GB, optional). Remote ADB host `100.101.102.21:5037` is currently unreachable → release step 8's install is silently skipped.
- No Jellyfin server reachable from this session → Quick Connect/playback verified by the test suite; live smoke test only if a server URL is provided.
- Gogs credentials for publishing live in gitignored `android/keystore/gogs_credentials` + `gogs_token` (copied from source, mode 600, never committed).

---

## G. Risks

- Status-strip adaptation (A3) is the only deliberate visual deviation from the source screens; everything else is pixel-identical by construction.
- First Gradle build downloads dependencies into `.toolchain/` — slower first build only.
- The rebranded `Client=`/`Device=` header values mean Jellyfin lists the new app as a separate device from CarDash; expected.
