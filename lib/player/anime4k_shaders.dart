import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

const anime4kShaderAssets = <String>[
  'assets/shaders/anime4k/Anime4K_Clamp_Highlights.glsl',
  'assets/shaders/anime4k/Anime4K_Restore_CNN_S.glsl',
  'assets/shaders/anime4k/Anime4K_Upscale_CNN_x2_S.glsl',
];

abstract class Anime4kShaderResolver {
  Future<List<String>> resolve();
}

class AssetAnime4kShaderResolver implements Anime4kShaderResolver {
  @override
  Future<List<String>> resolve() async {
    final dir = await _shadersDirectory();
    final paths = <String>[];
    for (final asset in anime4kShaderAssets) {
      final name = asset.substring(asset.lastIndexOf('/') + 1);
      final file = File('${dir.path}/$name');
      final data = await rootBundle.load(asset);
      if (!file.existsSync() || file.lengthSync() != data.lengthInBytes) {
        await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      }
      paths.add(file.path);
    }
    return paths;
  }

  Future<Directory> _shadersDirectory() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}/anime4k_shaders');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
