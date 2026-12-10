import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

import '../src/rust/frb_generated.dart';

// FRB deliberately rejects a second init even while its first Rust initializer
// is still awaiting a reply. Bootstrap retry must therefore share the original
// operation instead of racing it with another native initialization.
Future<void>? _nativeEngineInitialization;

Future<void> _openNativeRustEngine() {
  const tvOs = String.fromEnvironment('ZANZIBARR_TV_OS');
  if (tvOs == 'tizen') {
    final root = Platform.environment['AUL_ROOT_PATH'];
    if (root != null && root.isNotEmpty) {
      final path = '$root/lib/librust_lib_zanzibarr.so';
      if (File(path).existsSync()) {
        try {
          final library = ExternalLibrary.open(path);
          return RustLib.init(externalLibrary: library);
        } catch (error) {
          // A stale pre-launch path must not prevent the normal SONAME lookup.
          // FRB's Tizen runtime identifies as Linux and its Linux loader tries
          // librust_lib_zanzibarr.so from the app's native library directory.
          debugPrint(
            'Tizen absolute engine path failed; trying SONAME: $error',
          );
        }
      }
    }
  }
  return RustLib.init();
}

/// Loads the shared Rust engine exactly once per process. webOS resolves the
/// engine and its sibling runtime through `$ORIGIN`; desktop/mobile and the
/// Tizen SONAME fallback retain FRB's normal loader.
Future<void> initializeNativeRustEngine() =>
    _nativeEngineInitialization ??= _openNativeRustEngine();
