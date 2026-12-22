/// Confirms successful score mutations to the user.
///
/// The mobile app injects the native implementation (a short vibration on
/// platforms that support it); tests and platforms without native support
/// use the no-op implementation.
abstract interface class ScoreFeedback {
  /// Confirms a submission.
  Future<void> scoreSubmitted();

  /// Confirms a withdrawal.
  Future<void> scoreWithdrawn();
}

/// [ScoreFeedback] that does nothing; used on unsupported platforms.
class NoFeedback implements ScoreFeedback {
  const NoFeedback();

  @override
  Future<void> scoreSubmitted() async {}

  @override
  Future<void> scoreWithdrawn() async {}
}