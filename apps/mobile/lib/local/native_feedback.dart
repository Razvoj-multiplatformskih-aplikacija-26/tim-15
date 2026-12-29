import 'package:scoreboard_platform/scoreboard_platform.dart' as platform;

import 'feedback.dart';


class NativeScoreFeedback implements ScoreFeedback {
  const NativeScoreFeedback() : _delegate = const platform.ScoreFeedback();

  final platform.ScoreFeedback _delegate;

  @override
  Future<void> scoreSubmitted() => _delegate.scoreSubmitted();

  @override
  Future<void> scoreWithdrawn() => _delegate.scoreWithdrawn();
}
