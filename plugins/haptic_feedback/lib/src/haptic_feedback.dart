import 'package:flutter/services.dart';

/// Triggers short vibrational pulses on score-related events.
///
/// Android is implemented natively by the bundled Kotlin plugin; every other
/// platform is a no-op, so calling code never needs platform checks.
class HapticFeedbackPlugin {
  const HapticFeedbackPlugin._();

  static const MethodChannel _channel = MethodChannel('haptic_feedback/vibrate');

  /// Emits a short vibration when the current platform supports it.
  ///
  /// Completes with `true` when a vibration was requested and `false` when
  /// the platform does not implement this plugin. Never throws.
  static Future<bool> vibrate() async {
    try {
      return await _channel.invokeMethod<bool>('vibrate') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}