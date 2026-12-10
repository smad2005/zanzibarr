import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zanzibarr/player/external_player.dart';

void main() {
  test('external player receives only the active loopback stream', () async {
    final targets = <Uri>[];
    final opened = await openStreamInExternalPlayer(
      streamUrl: 'http://127.0.0.1:8123/video.mkv',
      launcher: (uri) async {
        targets.add(uri);
        return true;
      },
    );
    expect(opened, isTrue);
    expect(targets.single.toString(), 'http://127.0.0.1:8123/video.mkv');
  });

  test(
    'external player rejects LAN tokens, other hosts and non-http URLs',
    () async {
      var launches = 0;
      for (final url in [
        'http://192.168.1.20/cast/secret/video.mkv',
        'https://127.0.0.1/video.mkv',
        'file:///tmp/video.mkv',
        'not-a-url',
      ]) {
        final opened = await openStreamInExternalPlayer(
          streamUrl: url,
          launcher: (_) async {
            launches++;
            return true;
          },
        );
        expect(opened, isFalse);
      }
      expect(launches, 0);
      expect(
        await openStreamInExternalPlayer(
          streamUrl: null,
          launcher: (_) async => true,
        ),
        isFalse,
      );
    },
  );

  test(
    'Android external-player intent is a chooser and repeats loopback validation',
    () {
      final source = File(
        'android/app/src/main/kotlin/com/zanzibarr/zanzibarr/MainActivity.kt',
      ).readAsStringSync();
      expect(source, contains('zanzibarr/external_player'));
      expect(source, contains('setDataAndType(uri, "video/*")'));
      expect(
        source,
        contains('Intent.createChooser(intent, "Open video with")'),
      );
      expect(
        source,
        contains('uri.scheme != "http" || uri.host != "127.0.0.1"'),
      );
    },
  );
}
