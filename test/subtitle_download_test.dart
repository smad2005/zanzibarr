import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:zanzibarr/player/subtitle_download.dart';

void main() {
  test('suggested name uses the basename stem and sanitizes it', () {
    expect(
      SubtitleZipSaver.suggestedName(r'C:\Shows\My:Show?.S01E02.mkv'),
      'My_Show_.S01E02.subtitles.zip',
    );
    expect(
      SubtitleZipSaver.suggestedName('/videos/Show.MKV'),
      'Show.subtitles.zip',
    );
    expect(
      SubtitleZipSaver.suggestedName('archive.tar.gz'),
      'archive.tar.subtitles.zip',
    );
    expect(SubtitleZipSaver.suggestedName(''), 'subtitles.zip');
    expect(SubtitleZipSaver.suggestedName('   .mkv'), 'subtitles.zip');
  });

  test(
    'reads external URI tracks and ignores embedded or missing ones',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'subtitle-tracks-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final srt = File('${directory.path}${Platform.pathSeparator}Show.en.srt');
      await srt.writeAsString('1\n00:00:01,000 --> 00:00:02,000\nHi\n');
      final ass = File('${directory.path}${Platform.pathSeparator}Show.ru.ass');
      await ass.writeAsBytes([1, 2, 3]);
      final missing = File(
        '${directory.path}${Platform.pathSeparator}missing.srt',
      );

      final files = await SubtitleZipSaver.readExternalTracks([
        SubtitleTrack.uri(srt.path),
        SubtitleTrack.uri(srt.path),
        SubtitleTrack.uri(missing.path),
        const SubtitleTrack('1', 'embedded', 'eng'),
        SubtitleTrack.uri(ass.path),
      ]);

      expect(files.map((file) => file.name), ['Show.en.srt', 'Show.ru.ass']);
      expect(files.first.bytes, srt.readAsBytesSync());
      expect(files.last.bytes, [1, 2, 3]);
    },
  );

  test('Android save writes to the public Downloads folder first', () async {
    final publicDirectory = await Directory.systemTemp.createTemp(
      'subtitle-public-',
    );
    addTearDown(() => publicDirectory.delete(recursive: true));

    final path = await SubtitleZipSaver.saveMobileZip(
      [1, 2, 3],
      suggestedName: 'Show.subtitles.zip',
      isAndroid: true,
      publicDownloads: publicDirectory,
    );

    expect(
      path,
      '${publicDirectory.path}${Platform.pathSeparator}Show.subtitles.zip',
    );
    expect(File(path).readAsBytesSync(), [1, 2, 3]);
  });

  test(
    'Android save falls back when the public folder is unwritable',
    () async {
      final base = await Directory.systemTemp.createTemp('subtitle-missing-');
      addTearDown(() => base.delete(recursive: true));
      final missing = Directory('${base.path}${Platform.pathSeparator}missing');
      final fallbackDirectory = await Directory.systemTemp.createTemp(
        'subtitle-fallback-',
      );
      addTearDown(() => fallbackDirectory.delete(recursive: true));

      final path = await SubtitleZipSaver.saveMobileZip(
        [4, 5],
        suggestedName: 'Show.subtitles.zip',
        isAndroid: true,
        publicDownloads: missing,
        downloadsDirectory: () async => fallbackDirectory,
      );

      expect(
        path,
        '${fallbackDirectory.path}${Platform.pathSeparator}Show.subtitles.zip',
      );
      expect(File(path).readAsBytesSync(), [4, 5]);
    },
  );

  test(
    'desktop save writes the picked location and returns null on cancel',
    () async {
      final directory = await Directory.systemTemp.createTemp('subtitle-save-');
      addTearDown(() => directory.delete(recursive: true));
      final target = '${directory.path}${Platform.pathSeparator}chosen.zip';

      final saved = await SubtitleZipSaver.saveZip(
        [7, 8, 9],
        suggestedName: 'Show.subtitles.zip',
        pickLocation: (_) async => target,
      );
      expect(saved, target);
      expect(File(target).readAsBytesSync(), [7, 8, 9]);

      final cancelled = await SubtitleZipSaver.saveZip(
        [1],
        suggestedName: 'Show.subtitles.zip',
        pickLocation: (_) async => null,
      );
      expect(cancelled, isNull);
    },
  );
}
