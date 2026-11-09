import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Impeller opt-out is application-scoped', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    final applicationStart = manifest.indexOf('<application');
    final applicationEnd = manifest.indexOf('</application>');
    final activityStart = manifest.indexOf('<activity');
    final activityEnd = manifest.indexOf('</activity>');
    final impeller = manifest.indexOf(
      'io.flutter.embedding.android.EnableImpeller',
    );

    expect(applicationStart, greaterThanOrEqualTo(0));
    expect(applicationEnd, greaterThan(applicationStart));
    expect(activityStart, greaterThan(applicationStart));
    expect(activityEnd, greaterThan(activityStart));
    expect(impeller, greaterThan(applicationStart));
    expect(impeller, lessThan(applicationEnd));
    // Flutter ignores this key under <activity>; keep it out of that block.
    expect(impeller < activityStart || impeller > activityEnd, isTrue);
  });

  test('manifest stays launcher-free and keeps only approved permissions', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android.intent.category.LAUNCHER'));
    expect(manifest, isNot(contains('android.intent.category.HOME')));
    expect(manifest, isNot(contains('QUERY_ALL_PACKAGES')));
    expect(manifest, isNot(contains('ACCESS_WIFI_STATE')));
    expect(manifest, isNot(contains('BLUETOOTH')));
    expect(manifest, isNot(contains('ACCESS_FINE_LOCATION')));
    expect(manifest, isNot(contains('BIND_NOTIFICATION_LISTENER_SERVICE')));
    expect(manifest, contains('android.permission.INTERNET'));
    expect(manifest, contains('android.permission.REQUEST_INSTALL_PACKAGES'));
    expect(manifest, contains('android.permission.FOREGROUND_SERVICE'));
    expect(
      manifest,
      contains('android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK'),
    );
    expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
  });
}
