import 'package:haptic_feedback/haptic_feedback.dart';

/// Short native vibration whenever a score is submitted or withdrawn.
///
/// The feedback is delivered through the [HapticFeedbackPlugin] MethodChannel;
/// platforms without a native implementation simply do not vibrate, so
/// callers never need platform checks.
class ScoreFeedback {
  const ScoreFeedback();

  /// Confirms a submission with a short vibration.
  Future<void> scoreSubmitted() => HapticFeedbackPlugin.vibrate();

  /// Confirms a withdrawal with a short vibration.
  Future<void> scoreWithdrawn() => HapticFeedbackPlugin.vibrate();
}