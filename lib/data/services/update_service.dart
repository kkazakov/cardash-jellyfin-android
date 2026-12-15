import 'dart:convert';
import 'dart:io';

import '../models/update_info.dart';

class UpdateException implements Exception {
  UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Checks the public GitHub releases API. This is a notification only;
/// installing an update remains a user action from the release page.
class UpdateService {
  static const repository = 'kkazakov/cardash-jellyfin-android';
  static const _baseUrl = 'https://github.com';
  static const _apiUrl =
      'https://api.github.com/repos/$repository/releases?per_page=100';
  static const releasePageUrl = '$_baseUrl/$repository/releases';

  Future<UpdateInfo> check(String currentVersion) async {
    final uri = Uri.parse(_apiUrl);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'CarDash Jellyfin/$currentVersion',
      );
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set('X-GitHub-Api-Version', '2022-11-28');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw UpdateException(
          'Release server returned ${response.statusCode}.',
        );
      }
      final body = await response.transform(utf8.decoder).join();
      return parseGithubReleases(jsonDecode(body), currentVersion);
    } on UpdateException {
      rethrow;
    } catch (error) {
      throw UpdateException('Could not check for updates: $error');
    } finally {
      client.close(force: true);
    }
  }

  static UpdateInfo parseGithubReleases(
    Object? decoded,
    String currentVersion,
  ) {
    if (decoded is! List) {
      throw UpdateException('Unexpected release response.');
    }

    final releases = <_Release>[];
    for (final raw in decoded) {
      if (raw is! Map) continue;
      if (raw['draft'] == true || raw['prerelease'] == true) continue;
      final tag = raw['tag_name'];
      if (tag is! String) continue;
      final version = _normaliseVersion(tag);
      if (version == null) continue;
      final downloadUrl = _apkDownloadUrl(raw['assets'], version);
      if (downloadUrl == null) continue;
      releases.add(_Release(version: version, downloadUrl: downloadUrl));
    }
    if (releases.isEmpty) {
      throw UpdateException('No published releases with an APK found.');
    }
    releases.sort((a, b) => compareVersions(b.version, a.version));
    final latest = releases.first;
    final available = compareVersions(latest.version, currentVersion) > 0;
    return UpdateInfo(
      currentVersion: currentVersion,
      latestVersion: latest.version,
      available: available,
      releasePageUrl: releasePageUrl,
      downloadUrl: latest.downloadUrl,
    );
  }

  static String? _apkDownloadUrl(Object? rawAssets, String version) {
    if (rawAssets is! List) return null;
    final expected = 'cardash-jellyfin-$version.apk';
    String? fallback;
    for (final raw in rawAssets) {
      if (raw is! Map) continue;
      final name = raw['name'];
      final url = raw['browser_download_url'];
      if (name is! String || url is! String) continue;
      final trimmedUrl = url.trim();
      if (trimmedUrl.isEmpty || !_isTrustedDownloadUrl(trimmedUrl)) continue;
      if (name.trim() == expected) return trimmedUrl;
      if (fallback == null && name.trim().toLowerCase().endsWith('.apk')) {
        fallback = trimmedUrl;
      }
    }
    return fallback;
  }

  static bool _isTrustedDownloadUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'github.com' &&
        uri.path.startsWith('/$repository/releases/download/');
  }

  static String? _normaliseVersion(String tag) {
    final value = tag.replaceFirst(RegExp(r'^[vV]'), '').trim();
    return RegExp(r'^\d+\.\d+\.\d+$').hasMatch(value) ? value : null;
  }
}

/// Compares dot-separated numeric versions. Returns <0 when [a] is older.
int compareVersions(String a, String b) {
  List<int> parts(String value) {
    final clean = value.replaceFirst(RegExp(r'^[vV]'), '');
    final numbers = clean
        .split('.')
        .map((part) => int.tryParse(part) ?? 0)
        .toList();
    while (numbers.length < 3) {
      numbers.add(0);
    }
    return numbers;
  }

  final left = parts(a);
  final right = parts(b);
  for (var index = 0; index < 3; index++) {
    final compared = left[index].compareTo(right[index]);
    if (compared != 0) return compared;
  }
  return 0;
}

class _Release {
  const _Release({required this.version, required this.downloadUrl});

  final String version;
  final String downloadUrl;
}
