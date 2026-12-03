import 'package:flutter/services.dart';

/// The only place in Dart that talks to the native haptics channel.
///
/// The Android side lives in `android/.../MainActivity.kt`. Every call is
/// fire-and-forget and fails silently: if the platform has no handler
/// (e.g. iOS, tests) or the device has no vibrator, the game just continues.
class HapticsService {
  const HapticsService();

  static const MethodChannel _channel = MethodChannel('merge2048/haptics');

  /// Short, light vibration when tiles merge.
  Future<void> merge() => _invoke('merge');

  /// Stronger double vibration when the game ends.
  Future<void> gameOver() => _invoke('gameOver');

  Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // No native implementation on this platform: ignore.
    } on PlatformException {
      // Native side failed: haptics are optional, so ignore.
    }
  }
}
