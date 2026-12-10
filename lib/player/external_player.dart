import 'package:flutter/services.dart';

const _channel = MethodChannel('zanzibarr/external_player');

typedef ExternalPlayerLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchExternalPlayer(Uri uri) async =>
    await _channel.invokeMethod<bool>('openExternalPlayer', {
      'url': uri.toString(),
    }) ??
    false;

/// Hands only the active unauthenticated loopback stream to Android's native
/// video-player resolver. LAN/cast tokens and arbitrary URLs are rejected.
Future<bool> openStreamInExternalPlayer({
  required String? streamUrl,
  ExternalPlayerLauncher launcher = _launchExternalPlayer,
}) async {
  if (streamUrl == null) return false;
  final uri = Uri.tryParse(streamUrl);
  if (uri == null || uri.scheme != 'http' || uri.host != '127.0.0.1') {
    return false;
  }
  final opened = await launcher(uri);
  if (!opened) throw StateError('external player launch returned false');
  return true;
}
