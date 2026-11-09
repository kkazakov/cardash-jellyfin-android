import 'package:flutter/services.dart';

import '../models/system_status.dart';
import '../models/update_info.dart';

class LauncherPlatformException implements Exception {
  LauncherPlatformException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thin, testable boundary around Android's volume, keep-awake and update
/// APIs. The Jellyfin playback service has its own platform boundary.
abstract class LauncherPlatform {
  Future<VolumeInfo> getVolume();

  Future<void> setVolume(int index);

  Future<void> setKeepScreenOn(bool enabled);

  Future<bool> openUrl(String url);

  Future<UpdateInstallResult> downloadAndInstallUpdate(String url);
}

class NativeBridge implements LauncherPlatform {
  static const _systemChannel = MethodChannel(
    'com.wasp.cardash_jellyfin/system',
  );
  static const _appsChannel = MethodChannel('com.wasp.cardash_jellyfin/apps');

  @override
  Future<VolumeInfo> getVolume() async {
    try {
      final raw = await _systemChannel.invokeMethod<dynamic>('getVolume');
      return raw is Map ? VolumeInfo.fromMap(raw) : const VolumeInfo();
    } on PlatformException {
      return const VolumeInfo();
    } on MissingPluginException {
      return const VolumeInfo();
    }
  }

  @override
  Future<void> setKeepScreenOn(bool enabled) async {
    try {
      await _systemChannel.invokeMethod<dynamic>('setKeepScreenOn', {
        'enabled': enabled,
      });
    } on PlatformException {
      // Older builds simply keep the window behaviour unchanged.
    } on MissingPluginException {
      // Nothing to apply outside Android.
    }
  }

  @override
  Future<void> setVolume(int index) async {
    try {
      await _systemChannel.invokeMethod<dynamic>('setVolume', {'index': index});
    } on PlatformException {
      // Volume can be unavailable on some emulators; the UI keeps its local
      // value and will reconcile on the next poll.
    } on MissingPluginException {
      // Nothing to synchronise when running outside Android.
    }
  }

  @override
  Future<bool> openUrl(String url) async {
    try {
      return await _appsChannel.invokeMethod<bool>('openUrl', {'url': url}) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<UpdateInstallResult> downloadAndInstallUpdate(String url) async {
    try {
      final raw = await _appsChannel.invokeMethod<dynamic>(
        'downloadAndInstallUpdate',
        {'url': url},
      );
      if (raw is Map) return UpdateInstallResult.fromMap(raw);
      return const UpdateInstallResult(
        started: false,
        permissionRequired: false,
        message: 'The update installer did not start.',
      );
    } on PlatformException catch (error) {
      return UpdateInstallResult(
        started: false,
        permissionRequired: false,
        message: error.message ?? 'Could not download the update.',
      );
    } on MissingPluginException {
      return const UpdateInstallResult(
        started: false,
        permissionRequired: false,
        message: 'The Android update bridge is unavailable.',
      );
    }
  }
}
