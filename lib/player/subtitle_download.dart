import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';

import '../src/rust/api/streaming.dart';

class SubtitleZipSaver {
  static const _publicDownloads = '/storage/emulated/0/Download';

  static const _zipTypeGroup = [
    XTypeGroup(label: 'ZIP', extensions: ['zip']),
  ];

  static String suggestedName(String filename) {
    final base = _basename(filename);
    final dot = base.lastIndexOf('.');
    final stem = dot > 0 ? base.substring(0, dot) : base;
    final safe = _sanitize(stem);
    return safe.isEmpty ? 'subtitles.zip' : '$safe.subtitles.zip';
  }

  static Future<List<ExternalSubtitleFile>> readExternalTracks(
    Iterable<SubtitleTrack> tracks,
  ) async {
    final files = <ExternalSubtitleFile>[];
    final seen = <String>{};
    for (final track in tracks) {
      if (!track.uri) continue;
      final path = track.id;
      if (path.isEmpty || !seen.add(path)) continue;
      try {
        final bytes = await File(path).readAsBytes();
        files.add(
          ExternalSubtitleFile(name: _externalName(track, path), bytes: bytes),
        );
      } catch (_) {}
    }
    return files;
  }

  static Future<String?> saveZip(
    List<int> bytes, {
    required String suggestedName,
    Future<String?> Function(String suggestedName)? pickLocation,
  }) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final target = await (pickLocation ?? _pickZipLocation)(suggestedName);
      if (target == null || target.isEmpty) return null;
      await File(target).writeAsBytes(bytes, flush: true);
      return target;
    }
    return saveMobileZip(bytes, suggestedName: suggestedName);
  }

  static Future<String> saveMobileZip(
    List<int> bytes, {
    required String suggestedName,
    bool? isAndroid,
    Directory? publicDownloads,
    Future<Directory?> Function()? downloadsDirectory,
  }) async {
    if (isAndroid ?? Platform.isAndroid) {
      final directory = publicDownloads ?? Directory(_publicDownloads);
      final target = '${directory.path}${Platform.pathSeparator}$suggestedName';
      if (await _tryWrite(target, bytes)) return target;
    }
    final directory =
        await (downloadsDirectory ?? getDownloadsDirectory)() ??
        await getApplicationDocumentsDirectory();
    final target = '${directory.path}${Platform.pathSeparator}$suggestedName';
    await File(target).writeAsBytes(bytes, flush: true);
    return target;
  }

  static Future<bool> _tryWrite(String target, List<int> bytes) async {
    try {
      await File(target).writeAsBytes(bytes, flush: true);
      return true;
    } on FileSystemException {
      return false;
    }
  }

  static Future<String?> _pickZipLocation(String suggestedName) async {
    final location = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: _zipTypeGroup,
    );
    return location?.path;
  }

  static String _externalName(SubtitleTrack track, String path) {
    final base = _basename(path).trim();
    if (base.isNotEmpty) return base;
    final title = track.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    return 'subtitle.srt';
  }

  static String _basename(String path) {
    final slash = path.lastIndexOf('/');
    final backslash = path.lastIndexOf(r'\');
    final index = slash > backslash ? slash : backslash;
    return index >= 0 ? path.substring(index + 1) : path;
  }

  static String _sanitize(String value) {
    return value
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F\x7F]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '')
        .trim();
  }
}
