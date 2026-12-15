# CarDash Jellyfin releases

Universal Android APKs. Each build is signed with the project debug keystore so
in-place updates keep the same signature. It is suitable for sideloading and
local testing, not for Play Store distribution.

Starting with 1.1.0, the universal APK is attached to the GitHub release as
`cardash-jellyfin-<version>.apk` and the in-app updater reads the public GitHub
releases API. Historical 1.0.x files remain in this folder.

Install the latest release with:

```bash
gh release download v1.1.0 \
  --repo kkazakov/cardash-jellyfin-android \
  --pattern 'cardash-jellyfin-1.1.0.apk*'
adb install -r cardash-jellyfin-1.1.0.apk
```

Verify the download with:

```bash
sha256sum -c cardash-jellyfin-1.1.0.apk.sha256
```

## 1.1.0 — Horizon redesign

- **File:** `cardash-jellyfin-1.1.0.apk` (GitHub release asset)
- **Version:** 1.1.0 (versionCode 3)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `590f89b035657c65777c2ba49ee1615221c18f3aae1a8b193045c725653e6027`
- **Signing:** project debug key copied from CarDash (`C2:8E:5B:0B:…:BE:ED`).
- **Changes:** CarDash Horizon redesign — Deep Petrol / porcelain themes, Mint
  plus five accents, split dashboard with persistent Now Playing deck and
  three-column library, split album player + tracklist, 2×2 Settings Hub
  (General, Jellyfin, Playback, Updates), full-screen two-column genre picker,
  Navigation Spine and framed time-only status ribbon, first-run auto-open of
  Jellyfin setup, deterministic offline album artwork, and GitHub release update
  checks.

## 1.0.1 — header cleanup and non-fullscreen

- **File:** `cardash-jellyfin-1.0.1.apk`
- **Version:** 1.0.1 (versionCode 2)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `b9e6da7b3b96c61ce738fae6a44f3cbcb005b8d5d3f1e2c9e74b6ec834780847`
- **Signing:** project debug key copied from CarDash (`C2:8E:5B:0B:…:BE:ED`).
- **Changes:** the album page drops its Home button and the dashboard drops its
  back button; the top-right corner of both screens shows the time only. The
  app is no longer fullscreen — Android system bars stay visible.

## 1.0.0 — first standalone release

- **File:** `cardash-jellyfin-1.0.0.apk`
- **Version:** 1.0.0 (versionCode 1)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `eac1127cb9d0138c5ab6985c39782e26c6a522a62224c30c227e16f2911e4530`
- **Signing:** project debug key copied from CarDash (`C2:8E:5B:0B:…:BE:ED`).
- **Changes:** first release of the standalone Jellyfin client extracted from
  CarDash 1.2.10. Keeps the Jellyfin dashboard, album page, Quick Connect,
  favorites, genre grouping, streaming quality and Media3 background playback;
  drops the launcher, OBD-II, speed, weather, notification-listener and PIN
  features. The status strip is time + Home, Home/back follow the dashboard-root
  model, and Settings is trimmed to General, Jellyfin and Updates.
