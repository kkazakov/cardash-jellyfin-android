import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/accent_choice.dart';
import '../../core/theme/theme_preference.dart';
import '../models/jellyfin_library.dart';

/// Persists CarDash Jellyfin configuration. This is the single source of truth
/// for appearance, the automatic night window, the keep-awake preference and
/// the Jellyfin pairing, genre and streaming-quality settings.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _themeKey = 'settings.theme';
  static const _nightStartKey = 'settings.nightStartMinutes';
  static const _nightEndKey = 'settings.nightEndMinutes';
  static const _accentKey = 'settings.accent';
  static const _showBatteryKey = 'settings.showBattery';
  static const _keepScreenOnKey = 'display.keepScreenOn';
  static const _jellyfinEnabledKey = 'jellyfin.enabled';
  static const _jellyfinServerUrlKey = 'jellyfin.serverUrl';
  static const _jellyfinDeviceIdKey = 'jellyfin.deviceId';
  static const _jellyfinServerNameKey = 'jellyfin.serverName';
  static const _jellyfinUserIdKey = 'jellyfin.userId';
  static const _jellyfinUserNameKey = 'jellyfin.userName';
  static const _jellyfinGenreFamiliesKey = 'jellyfin.genreFamilies';
  static const _jellyfinAudioQualityKey = 'jellyfin.audioQuality';

  ThemePreference get themePreference {
    return ThemePreference.fromStorage(_prefs.getString(_themeKey));
  }

  int get nightStartMinutes => _prefs.getInt(_nightStartKey) ?? 19 * 60;

  int get nightEndMinutes => _prefs.getInt(_nightEndKey) ?? 7 * 60;

  AccentChoice get accent {
    return AccentChoice.fromStorage(_prefs.getString(_accentKey));
  }

  bool get showBattery => _prefs.getBool(_showBatteryKey) ?? true;

  /// Whether the Jellyfin integration is enabled. The access token is kept in
  /// secure storage; this flag and the URL are safe in preferences.
  bool get jellyfinEnabled => _prefs.getBool(_jellyfinEnabledKey) ?? false;

  String get jellyfinServerUrl {
    return _prefs.getString(_jellyfinServerUrlKey)?.trim() ?? '';
  }

  String? get jellyfinServerName {
    final value = _prefs.getString(_jellyfinServerNameKey)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  String? get jellyfinUserId {
    final value = _prefs.getString(_jellyfinUserIdKey)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  String? get jellyfinUserName {
    final value = _prefs.getString(_jellyfinUserNameKey)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  /// Direct play by default. Bitrate choices request a Jellyfin audio transcode.
  JellyfinAudioQuality get jellyfinAudioQuality {
    return JellyfinAudioQuality.fromStorage(
      _prefs.getString(_jellyfinAudioQualityKey),
    );
  }

  /// The dashboard keeps the display awake by default.
  bool get keepScreenOn {
    return _prefs.getBool(_keepScreenOnKey) ?? true;
  }

  Future<void> setThemePreference(ThemePreference preference) {
    return _prefs.setString(_themeKey, preference.storageValue);
  }

  Future<void> setAccent(AccentChoice accent) {
    return _prefs.setString(_accentKey, accent.storageValue);
  }

  Future<void> setShowBattery(bool show) {
    return _prefs.setBool(_showBatteryKey, show);
  }

  Future<void> setJellyfinEnabled(bool enabled) {
    return _prefs.setBool(_jellyfinEnabledKey, enabled);
  }

  Future<void> setJellyfinServerUrl(String url) {
    final value = url.trim();
    if (value.isEmpty) return _prefs.remove(_jellyfinServerUrlKey);
    return _prefs.setString(_jellyfinServerUrlKey, value);
  }

  Future<void> setJellyfinServerName(String? name) {
    final value = name?.trim();
    if (value == null || value.isEmpty) {
      return _prefs.remove(_jellyfinServerNameKey);
    }
    return _prefs.setString(_jellyfinServerNameKey, value);
  }

  Future<void> setJellyfinUserName(String? name) {
    final value = name?.trim();
    if (value == null || value.isEmpty) {
      return _prefs.remove(_jellyfinUserNameKey);
    }
    return _prefs.setString(_jellyfinUserNameKey, value);
  }

  Future<void> setJellyfinAudioQuality(JellyfinAudioQuality quality) {
    return _prefs.setString(_jellyfinAudioQualityKey, quality.name);
  }

  Future<void> setJellyfinSession({
    required String userId,
    required String userName,
  }) async {
    await _prefs.setString(_jellyfinUserIdKey, userId);
    await _prefs.setString(_jellyfinUserNameKey, userName);
  }

  /// Drops the cached profile but keeps the device id and server URL so the
  /// user can pair again without retyping the address.
  Future<void> clearJellyfinSession() async {
    await _prefs.remove(_jellyfinServerNameKey);
    await _prefs.remove(_jellyfinUserIdKey);
    await _prefs.remove(_jellyfinUserNameKey);
  }

  /// Genres selected for the Random row, stored as `{id,label}` pairs so the
  /// picker and dashboard can show labels while offline. At most five.
  List<JellyfinGenreSelection> get jellyfinGenreSelections {
    final raw = _prefs.getString(_jellyfinGenreFamiliesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (entry) => JellyfinGenreSelection.fromJson(
              Map<String, dynamic>.from(entry),
            ),
          )
          .where((selection) => selection.id.isNotEmpty)
          .take(5)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> setJellyfinGenreSelections(
    List<JellyfinGenreSelection> selections,
  ) {
    final capped = selections.take(5).toList(growable: false);
    return _prefs.setString(
      _jellyfinGenreFamiliesKey,
      jsonEncode(capped.map((selection) => selection.toJson()).toList()),
    );
  }

  /// A stable per-install device id for Quick Connect. Jellyfin shows it in
  /// its device list, so it must not change between launches.
  Future<String> ensureJellyfinDeviceId() async {
    final existing = _prefs.getString(_jellyfinDeviceIdKey)?.trim();
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _prefs.setString(_jellyfinDeviceIdKey, id);
    return id;
  }

  Future<void> setKeepScreenOn(bool enabled) {
    return _prefs.setBool(_keepScreenOnKey, enabled);
  }

  Future<void> setNightWindow({
    required int startMinutes,
    required int endMinutes,
  }) async {
    await _prefs.setInt(_nightStartKey, startMinutes);
    await _prefs.setInt(_nightEndKey, endMinutes);
  }
}
