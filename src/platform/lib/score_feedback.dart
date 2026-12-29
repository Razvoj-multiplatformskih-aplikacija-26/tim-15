import 'package:haptic_feedback/haptic_feedback.dart';


class ScoreFeedback {
  const ScoreFeedback();


  Future<void> scoreSubmitted() => HapticFeedbackPlugin.vibrate();


  Future<void> scoreWithdrawn() => HapticFeedbackPlugin.vibrate();
}
