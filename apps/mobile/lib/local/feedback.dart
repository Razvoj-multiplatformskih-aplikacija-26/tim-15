
abstract interface class ScoreFeedback {

  Future<void> scoreSubmitted();


  Future<void> scoreWithdrawn();
}


class NoFeedback implements ScoreFeedback {
  const NoFeedback();

  @override
  Future<void> scoreSubmitted() async {}

  @override
  Future<void> scoreWithdrawn() async {}
}
