import 'dart:developer';

import 'package:chain_reaction/core/services/platform_support.dart';
import 'package:vibration/vibration.dart';

/// Vibration feedback. Every method is a no-op where the plugin has no
/// implementation (see [isSupported]) or the device has no vibrator.
class HapticService {
  /// Whether the `vibration` plugin exists on this platform: Android and iOS.
  static bool get isSupported => isMobilePlatform;

  Future<bool>? _hasVibrator;

  Future<bool> get _canVibrate => _hasVibrator ??= _detectVibrator();

  Future<bool> _detectVibrator() async {
    if (!isSupported) return false;
    try {
      return await Vibration.hasVibrator();
    } on Object catch (error) {
      log('Vibrator query failed', name: 'haptics', error: error);
      return false;
    }
  }

  Future<void> _pulse(int duration, int amplitude) async {
    if (!await _canVibrate) return;
    await Vibration.vibrate(duration: duration, amplitude: amplitude);
  }

  Future<void> lightImpact() => _pulse(15, 60);

  Future<void> mediumImpact() => _pulse(30, 128);

  Future<void> heavyImpact() => _pulse(50, 255);

  Future<void> explosionPattern() async {
    if (!await _canVibrate) return;
    // Pattern: wait, vibrate, wait, vibrate...
    await Vibration.vibrate(pattern: [0, 20, 30, 40]);
  }
}
