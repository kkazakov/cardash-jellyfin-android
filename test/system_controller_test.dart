import 'package:cardash_jellyfin/data/models/system_status.dart';
import 'package:cardash_jellyfin/data/models/update_info.dart';
import 'package:cardash_jellyfin/data/services/native_bridge.dart';
import 'package:cardash_jellyfin/features/home/system_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _VolumePlatform implements LauncherPlatform {
  bool applyWrites = false;
  VolumeInfo volume = const VolumeInfo(index: 8, max: 15);
  final List<int> volumeWrites = [];

  @override
  Future<VolumeInfo> getVolume() async => volume;

  @override
  Future<void> setVolume(int index) async {
    volumeWrites.add(index);
    if (applyWrites) {
      volume = volume.copyWith(index: index);
    }
  }

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

  @override
  Future<bool> openUrl(String url) async => true;

  @override
  Future<UpdateInstallResult> downloadAndInstallUpdate(String url) async {
    return const UpdateInstallResult(
      started: false,
      permissionRequired: false,
      message: 'not started',
    );
  }
}

void main() {
  test('fixed car volume ignores software volume changes', () async {
    final platform = _VolumePlatform()
      ..volume = const VolumeInfo(index: 100, max: 100, fixed: true);
    final controller = SystemController(platform);
    await controller.start();
    addTearDown(controller.dispose);

    expect(controller.isVolumeFixed, isTrue);
    await controller.setVolume(25);
    await controller.toggleMute();

    expect(platform.volumeWrites, isEmpty);
    expect(controller.volume.index, 100);
    controller.stop();
  });

  test('a rejected volume write keeps the requested level', () async {
    final platform = _VolumePlatform()
      ..volume = const VolumeInfo(
        index: 100,
        max: 100,
        streams: {'music': 100, 'system': 8},
      );
    final controller = SystemController(platform);
    await controller.start();
    addTearDown(controller.dispose);

    await controller.setVolume(25);

    expect(platform.volumeWrites, contains(25));
    expect(controller.volume.index, 25);
    expect(controller.volumeUnconfirmed, isFalse);

    controller.toggleVolumeDiagnostics();
    expect(controller.volumeDiagnostics, contains('25 -> 100'));
    expect(controller.volumeDiagnostics, contains('music 100'));

    controller.toggleVolumeDiagnostics();
    expect(controller.volumeDiagnostics, isNull);
    controller.stop();
  });

  test('a confirmed volume write adopts the car level', () async {
    final platform = _VolumePlatform()
      ..applyWrites = true
      ..volume = const VolumeInfo(index: 8, max: 15);
    final controller = SystemController(platform);
    await controller.start();
    addTearDown(controller.dispose);

    await controller.setVolume(3);

    expect(platform.volumeWrites, contains(3));
    expect(controller.volume.index, 3);
    expect(controller.volumeUnconfirmed, isFalse);
    controller.stop();
  });

  test(
    'volume adjusts in steps and mute restores the previous level',
    () async {
      final platform = _VolumePlatform()
        ..applyWrites = true
        ..volume = const VolumeInfo(index: 8, max: 15);
      final controller = SystemController(platform);
      await controller.start();
      addTearDown(controller.dispose);

      await controller.adjustVolume(1);
      expect(controller.volume.index, 9);

      await controller.toggleMute();
      expect(controller.volume.index, 0);
      expect(controller.isMuted, isTrue);

      await controller.toggleMute();
      expect(controller.volume.index, 9);
      expect(controller.isMuted, isFalse);
      controller.stop();
    },
  );
}
