import 'package:cardash_jellyfin/data/services/update_service.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _asset(String name, String url) {
  return {'name': name, 'browser_download_url': url};
}

Map<String, Object?> _release({
  required String tag,
  bool draft = false,
  bool prerelease = false,
  List<Map<String, Object?>> assets = const [],
}) {
  return {
    'tag_name': tag,
    'name': 'CarDash Jellyfin $tag',
    'draft': draft,
    'prerelease': prerelease,
    'assets': assets,
  };
}

String _downloadUrl(String version) {
  return 'https://github.com/kkazakov/cardash-jellyfin-android/releases/download/'
      'v$version/cardash-jellyfin-$version.apk';
}

void main() {
  test('selects the highest published release and its APK asset', () {
    final info = UpdateService.parseGithubReleases([
      _release(
        tag: 'v1.0.1',
        assets: [_asset('cardash-jellyfin-1.0.1.apk', _downloadUrl('1.0.1'))],
      ),
      _release(
        tag: 'v1.1.0',
        assets: [
          _asset('notes.txt', 'https://github.com/example/notes.txt'),
          _asset('cardash-jellyfin-1.1.0.apk', _downloadUrl('1.1.0')),
        ],
      ),
      _release(
        tag: 'v2.0.0',
        draft: true,
        assets: [_asset('cardash-jellyfin-2.0.0.apk', _downloadUrl('2.0.0'))],
      ),
      _release(
        tag: 'v3.0.0',
        prerelease: true,
        assets: [_asset('cardash-jellyfin-3.0.0.apk', _downloadUrl('3.0.0'))],
      ),
    ], '1.0.1');

    expect(info.latestVersion, '1.1.0');
    expect(info.available, isTrue);
    expect(
      info.releasePageUrl,
      'https://github.com/kkazakov/cardash-jellyfin-android/releases',
    );
    expect(info.downloadUrl, _downloadUrl('1.1.0'));
  });

  test('ignores releases without a trusted APK asset', () {
    final info = UpdateService.parseGithubReleases([
      _release(
        tag: 'v1.1.2',
        assets: [_asset('notes.txt', 'https://github.com/example/notes.txt')],
      ),
      _release(
        tag: 'v1.1.3',
        assets: [
          _asset(
            'cardash-jellyfin-1.1.3.apk',
            'https://example.com/cardash-jellyfin-1.1.3.apk',
          ),
        ],
      ),
      _release(
        tag: 'v1.1.1',
        assets: [_asset('cardash-jellyfin-1.1.1.apk', _downloadUrl('1.1.1'))],
      ),
    ], '1.1.1');

    expect(info.latestVersion, '1.1.1');
    expect(info.available, isFalse);
    expect(info.downloadUrl, _downloadUrl('1.1.1'));
  });

  test('prefers the versioned APK asset over another APK', () {
    final info = UpdateService.parseGithubReleases([
      _release(
        tag: 'v1.1.0',
        assets: [
          _asset(
            'other.apk',
            'https://github.com/kkazakov/cardash-jellyfin-android/releases/download/'
                'v1.1.0/other.apk',
          ),
          _asset('cardash-jellyfin-1.1.0.apk', _downloadUrl('1.1.0')),
        ],
      ),
    ], '1.0.1');

    expect(info.downloadUrl, _downloadUrl('1.1.0'));
  });

  test('throws when no published release has an APK', () {
    expect(
      () => UpdateService.parseGithubReleases([
        _release(tag: 'v1.1.0'),
        _release(tag: 'nightly'),
      ], '1.0.1'),
      throwsA(isA<UpdateException>()),
    );
  });

  test('rejects a non-list response', () {
    expect(
      () => UpdateService.parseGithubReleases({'message': 'error'}, '1.0.1'),
      throwsA(isA<UpdateException>()),
    );
  });
}
