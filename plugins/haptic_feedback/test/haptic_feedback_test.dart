import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_feedback/haptic_feedback.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('haptic_feedback/vibrate');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('requests native vibration', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });
    expect(await HapticFeedbackPlugin.vibrate(), isTrue);
    expect(calls, ['vibrate']);
  });

  test('returns false when native implementation is unavailable', () async {
    expect(await HapticFeedbackPlugin.vibrate(), isFalse);
  });

  test('returns false when the platform reports failure', () async {
    messenger.setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'unavailable');
    });
    expect(await HapticFeedbackPlugin.vibrate(), isFalse);
  });
}
