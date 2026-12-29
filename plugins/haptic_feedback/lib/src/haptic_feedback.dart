import 'package:flutter/services.dart';


class HapticFeedbackPlugin {
  const HapticFeedbackPlugin._();

  static const MethodChannel _channel = MethodChannel('haptic_feedback/vibrate');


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
