import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:server/src/db/database.dart';
import 'package:server/src/http/error_handling.dart';

/// Server-side idempotency for operations replayed by offline clients.
///
/// A key is bound to the requesting user and to the hash of the request
/// body. Replaying the same key with the same body returns the stored
/// outcome without applying the effect again; reusing the key with a
/// different body (or by a different user) is rejected.
final class IdempotencyRepository {
  IdempotencyRepository(this._db);

  final Database _db;

  static String hashBody(String rawBody) =>
      sha256.convert(utf8.encode(rawBody)).toString();

  /// Runs [action] guarded by [key].
  ///
  /// - First use of the key: claims it, runs [action] and returns
  ///   (applied: true, action result). When [resultId] is provided, the
  ///   identifier of the created resource is stored with the claim so a
  ///   replay can answer with that same resource.
  /// - Repeated use with an identical body by the same user: returns
  ///   (applied: false, replayedResultId: stored id, if any) so the route
  ///   can answer with the original outcome without applying the effect
  ///   again.
  /// - The key reused with a different body, or by another user: throws
  ///   [IdempotencyMismatchException].
  Future<
    ({
      bool applied,
      T? result,
      int? replayedResultId,
      String? responseJson,
      int? responseStatus,
    })
  >
  guard<T>(
    String key,
    String userId,
    String bodyHash,
    Future<T> Function() action, {
    int? Function(T result)? resultId,
    String? Function(T result)? responseJson,
    int? responseStatus,
  }) => _db.tx((session) async {
    // Claim the key; a concurrent/earlier claim means this is a replay.
    final claimed = await session.execute(
      'INSERT INTO idempotency_keys (idempotency_key, user_id, request_hash) '
      'VALUES (\$1, \$2, \$3) ON CONFLICT (idempotency_key) DO NOTHING',
      parameters: [key, userId, bodyHash],
    );
    if (claimed.affectedRows == 1) {
      try {
        final result = await action();
        final createdId = resultId?.call(result);
        if (createdId != null) {
          await session.execute(
            'UPDATE idempotency_keys SET result_id = \$1 '
            'WHERE idempotency_key = \$2',
            parameters: [createdId, key],
          );
        }
        final payload = responseJson?.call(result);
        if (payload != null) {
          await session.execute(
            'UPDATE idempotency_keys SET response_json = \$1, response_status = \$2 '
            'WHERE idempotency_key = \$3',
            parameters: [payload, responseStatus ?? 200, key],
          );
        }
        return (
          applied: true,
          result: result,
          replayedResultId: null,
          responseJson: null,
          responseStatus: null,
        );
      } on Object {
        // The action failed; release the claim so a corrected retry with
        // the same key can still be applied.
        await session.execute(
          'DELETE FROM idempotency_keys WHERE idempotency_key = \$1',
          parameters: [key],
        );
        rethrow;
      }
    }

    final rows = await session.execute(
      'SELECT user_id, request_hash, result_id, response_json, response_status FROM idempotency_keys '
      'WHERE idempotency_key = \$1',
      parameters: [key],
    );
    if (rows.isEmpty) {
      // The conflicting claim vanished between insert and read; retry.
      throw StateError('Idempotency claim disappeared.');
    }
    final row = rows.first.toColumnMap();
    if (row['user_id'].toString() != userId ||
        row['request_hash'] as String != bodyHash) {
      throw const IdempotencyMismatchException();
    }
    return (
      applied: false,
      result: null,
      replayedResultId: row['result_id'] as int?,
      responseJson: row['response_json'] as String?,
      responseStatus: row['response_status'] as int?,
    );
  });

  /// Removes claims of a user, e.g. during maintenance.
  Future<void> clearUser(int userId) async => _db.pool.execute(
    'DELETE FROM idempotency_keys WHERE user_id = \$1',
    parameters: [userId],
  );
}
