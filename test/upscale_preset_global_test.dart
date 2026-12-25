import 'package:flutter_test/flutter_test.dart';
import 'package:zanzibarr/player/advanced_playback_controller.dart';
import 'package:zanzibarr/player/media_preferences.dart';
import 'package:zanzibarr/player/player_screen.dart';

class _MemoryStorage implements PlayerPreferenceStorage {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  test('global upscale preset wins over defaults of a newly opened media',
      () async {
    final storage = _MemoryStorage();
    final store = MediaPreferencesStore(storage: storage);

    await store.saveUpscalePreset('anime4k');

    final perMedia = await store.load('/downloads/another-release.nzb');
    final resolved = perMedia.copyWith(
      upscalePreset:
          await store.loadUpscalePreset() ?? perMedia.upscalePreset,
    );

    expect(perMedia.upscalePreset, MediaPreferences.defaultUpscalePreset);
    expect(resolved.upscalePreset, 'anime4k');
  });

  test('engine status badge names the actual active scaler', () {
    expect(upscalingPresetBadgeName(UpscalingPreset.lowPower), 'bilinear');
    expect(upscalingPresetBadgeName(UpscalingPreset.balanced), 'spline36');
    expect(upscalingPresetBadgeName(UpscalingPreset.quality), 'lanczos');
    expect(upscalingPresetBadgeName(UpscalingPreset.anime), 'anime');
    expect(upscalingPresetBadgeName(UpscalingPreset.anime4k), 'anime4k');
  });
}
