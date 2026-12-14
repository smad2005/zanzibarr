import 'dart:io';

import 'package:flutter/services.dart';

class GpuAdapterInfo {
  const GpuAdapterInfo({required this.name, required this.preference});

  final String name;
  final int preference;

  @override
  bool operator ==(Object other) =>
      other is GpuAdapterInfo &&
      other.name == name &&
      other.preference == preference;

  @override
  int get hashCode => Object.hash(name, preference);

  @override
  String toString() => 'GpuAdapterInfo($name, preference: $preference)';
}

class WindowsGpuAdapterService {
  WindowsGpuAdapterService({MethodChannel? channel, bool? isWindows})
    : _channel = channel ?? const MethodChannel(channelName),
      _isWindows = isWindows ?? Platform.isWindows;

  static const channelName = 'com.zanzibarr/window';
  static const listMethod = 'listGpuAdapters';
  static const setPreferenceMethod = 'setPreferredGpu';

  final MethodChannel _channel;
  final bool _isWindows;

  bool get isSupported => _isWindows;

  Future<List<GpuAdapterInfo>> listAdapters() async {
    if (!_isWindows) return const [];
    try {
      final raw = await _channel.invokeListMethod<Object?>(listMethod);
      if (raw == null) return const [];
      final adapters = <GpuAdapterInfo>[];
      final seen = <String>{};
      for (final entry in raw) {
        final String name;
        final num? dedicatedMemory;
        if (entry is Map) {
          final rawName = entry['name'];
          if (rawName is! String) continue;
          name = rawName.trim();
          final rawMemory = entry['dedicatedMemory'];
          dedicatedMemory = rawMemory is num ? rawMemory : null;
        } else if (entry is String) {
          name = entry.trim();
          dedicatedMemory = null;
        } else {
          continue;
        }
        if (name.isEmpty || !seen.add(name)) continue;
        adapters.add(
          GpuAdapterInfo(
            name: name,
            preference: _preferenceFor(name, dedicatedMemory),
          ),
        );
      }
      return adapters;
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  Future<bool> setPreferredGpu(int? preference) async {
    if (!_isWindows) return false;
    try {
      return await _channel.invokeMethod<bool>(
            setPreferenceMethod,
            preference == null ? null : {'preference': preference},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static int _preferenceFor(String name, num? dedicatedMemory) {
    final integratedName =
        name.contains('UHD') ||
        name.contains('HD Graphics') ||
        name.contains('Radeon(TM)') ||
        name.contains('Radeon Graphics') ||
        (name.contains('Iris') && !name.contains('MAX'));
    if (integratedName) return 1;
    if (dedicatedMemory != null) return dedicatedMemory == 0 ? 1 : 2;
    return 2;
  }
}
