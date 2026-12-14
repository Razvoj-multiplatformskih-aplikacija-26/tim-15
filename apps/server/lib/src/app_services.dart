import 'package:server/src/db/idempotency_repository.dart';
import 'package:server/src/db/scores_repository.dart';
import 'package:server/src/db/sessions_repository.dart';
import 'package:server/src/db/users_repository.dart';

final class AppServices {
  const AppServices({
    required this.scores,
    required this.users,
    required this.sessions,
    required this.sessionTtlSeconds,
    required this.idempotency,
  });

  final ScoresRepository scores;
  final UsersRepository users;
  final SessionsRepository sessions;
  final int sessionTtlSeconds;
  final IdempotencyRepository idempotency;
}
