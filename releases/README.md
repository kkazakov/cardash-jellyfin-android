# CarDash Jellyfin releases

Universal Android APKs. Each build is signed with the project debug keystore so
in-place updates keep the same signature. It is suitable for sideloading and
local testing, not for Play Store distribution.

Gogs limits release attachments to 32 MB, so the repository links the APK from
`raw/main/releases/` instead of attaching it to the release.

Install with:

```bash
adb install -r cardash-jellyfin-1.0.0.apk
```

Verify the download with:

```bash
sha256sum -c cardash-jellyfin-1.0.0.apk.sha256
```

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
