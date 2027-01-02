import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoreboard_platform/scoreboard_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('haptic_feedback/vibrate');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('Android: score feedback reaches the native vibration channel',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });

    await const ScoreFeedback().scoreSubmitted();
    await const ScoreFeedback().scoreWithdrawn();
    debugDefaultTargetPlatformOverride = null;

    expect(calls, ['vibrate', 'vibrate']);
  });

  test(
      'iOS: without a native implementation feedback completes as a no-op '
      'and never throws', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await expectLater(const ScoreFeedback().scoreSubmitted(), completes);
    await expectLater(const ScoreFeedback().scoreWithdrawn(), completes);
    debugDefaultTargetPlatformOverride = null;
  });

  test(
      'desktop: feedback is a no-op even when the channel reports nothing',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    messenger.setMockMethodCallHandler(channel, (call) async => null);

    await expectLater(const ScoreFeedback().scoreSubmitted(), completes);
    debugDefaultTargetPlatformOverride = null;
  });
}
