import 'package:scoreboard_platform/scoreboard_platform.dart' as platform;

import 'feedback.dart';

/// [ScoreFeedback] backed by the shared [platform.ScoreFeedback] port, which
/// emits a short vibration through the native haptic feedback plugin.
/// Unsupported platforms no-op inside the plugin.
class NativeScoreFeedback implements ScoreFeedback {
  const NativeScoreFeedback() : _delegate = const platform.ScoreFeedback();

  final platform.ScoreFeedback _delegate;

  @override
  Future<void> scoreSubmitted() => _delegate.scoreSubmitted();

  @override
  Future<void> scoreWithdrawn() => _delegate.scoreWithdrawn();
}